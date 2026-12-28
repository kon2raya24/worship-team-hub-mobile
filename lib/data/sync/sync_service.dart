import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthException, PostgrestException;
import 'package:uuid/uuid.dart';

import '../../core/supabase_client.dart';
import '../../features/auth/auth_errors.dart';
import '../../features/auth/biometric_service.dart';
import '../db/app_db.dart';

final appDbProvider = Provider<AppDb>((ref) {
  final db = AppDb();
  ref.onDispose(db.close);
  return db;
});

final syncServiceProvider = Provider<SyncService>((ref) {
  return SyncService(
    ref.read(appDbProvider),
    // Offline mode has no session; queued writes still need an author id.
    offlineUserId: () async =>
        ref.read(biometricServiceProvider)?.readUserId(),
  );
});

/// Whether a failed write should be retried later rather than given up on: the
/// connection dropped, the server is briefly down or rate limiting (429, 5xx,
/// PostgREST/Postgres connection errors), or the session needs a refresh.
bool isRetryable(Object e) =>
    isNetworkError(e) ||
    (e is PostgrestException &&
        RegExp(r'^(429|5\d\d|PGRST00\d|PGRST30[13]|08\w{3}|53\w{3}|57P\w\d)$')
            .hasMatch(e.code ?? ''));

/// One single-table write, storable as JSON so it can wait in the offline
/// queue and be replayed later.
class PendingWrite {
  PendingWrite.insert(this.table, Map<String, dynamic> this.values)
      : kind = 'insert',
        match = const {};
  PendingWrite.update(this.table, Map<String, dynamic> this.values, this.match)
      : kind = 'update';
  PendingWrite.delete(this.table, this.match)
      : kind = 'delete',
        values = null;

  /// A database function; [table] holds its name.
  PendingWrite.rpc(this.table, Map<String, dynamic> this.values)
      : kind = 'rpc',
        match = const {};

  PendingWrite.fromJson(Map<String, dynamic> j)
      : table = j['table'] as String,
        kind = j['kind'] as String,
        values = j['values'] as Map<String, dynamic>?,
        owner = j['owner'] as String?,
        rowBefore = j['row_before'] as String?,
        match = (j['match'] as Map<String, dynamic>).cast<String, Object>();

  final String table;
  final String kind; // insert | update | delete | rpc
  final Map<String, dynamic>? values;
  final Map<String, Object> match; // column → value, ANDed as .eq filters

  /// Who made it. Phones get shared: it must only be sent under their login.
  String? owner;

  /// For a song edit: only apply it if the row's `updated_at` is still in
  /// the second before this (the version it was made on), so it can't undo a
  /// change someone made in the meantime.
  String? rowBefore;

  Map<String, dynamic> toJson() => {
        'table': table,
        'kind': kind,
        'values': values,
        'match': match,
        'owner': owner,
        'row_before': rowBefore,
      };

  Future<void> run() async {
    if (kind == 'rpc') {
      await supabase.rpc<void>(table, params: values);
      return;
    }
    final t = supabase.from(table);
    var q = switch (kind) {
      'insert' => t.insert(values!),
      'update' => t.update(values!),
      _ => t.delete(),
    };
    for (final e in match.entries) {
      q = q.eq(e.key, e.value);
    }
    final guarded = rowBefore != null;
    if (guarded) {
      final from = DateTime.parse(rowBefore!).subtract(const Duration(seconds: 1));
      q = q.gte('updated_at', from.toIso8601String()).lt('updated_at', rowBefore!);
    }
    if (kind == 'update' && match.containsKey('id')) {
      // An update that finds no row (deleted, or not allowed) isn't an error
      // to the server, but the edit is lost all the same.
      if ((await q.select('id') as List).isEmpty) {
        // Already there: an earlier try got through but its reply was lost.
        if (guarded &&
            (await t
                    .select('id')
                    .eq('id', match['id']!)
                    .eq('updated_at', values!['updated_at'] as String))
                .isNotEmpty) {
          return;
        }
        throw const PostgrestException(message: 'No row updated', code: 'PGRST116');
      }
      return;
    }
    await q;
  }
}

/// Pulls songs + upcoming setlists from Supabase and writes them into Drift.
/// Last-write-wins; the local cache is treated as a read-through mirror.
class SyncService {
  SyncService(this._db, {required this.offlineUserId}) {
    _loadQueue().then(_count);
  }

  final AppDb _db;
  final Future<String?> Function() offlineUserId;

  /// Writes made offline, waiting to be sent. Shown in the offline banner.
  final ValueNotifier<int> pendingCount = ValueNotifier(0);

  /// How many offline writes the server has turned down since launch.
  final ValueNotifier<int> rejectedCount = ValueNotifier(0);

  /// How and when the last full sync ended, whoever started it (launch, pull,
  /// resume, reconnect). Shown in the home screen's badge.
  final ValueNotifier<(SyncResult, DateTime)?> lastSync = ValueNotifier(null);
  static const _kQueue = 'pending_writes';
  static const _kRefused = 'refused_song_edits';
  bool _syncing = false;
  Future<void> _pulls = Future.value();

  /// Runs cache pulls one after another. Without this a slow poll that
  /// started before a write could land after the write's re-pull and put the
  /// stale snapshot back.
  Future<T> _serial<T>(Future<T> Function() pull) {
    final result = _pulls.then((_) => pull());
    _pulls = result.then((_) {}, onError: (_) {});
    return result;
  }

  /// Pulls run as `anon` without a session; RLS then returns empty lists with
  /// no error, and replaceAll would wipe the offline cache. Never pull then.
  bool get _hasSession => supabase.auth.currentSession != null;

  Future<SyncResult> syncAll() async {
    if (_syncing || !_hasSession) return SyncResult.skipped;
    final result = await _syncAll();
    lastSync.value = (result, DateTime.now());
    return result;
  }

  Future<SyncResult> _syncAll() async {
    _syncing = true;
    try {
      await _serial(_flushQueue);
      // Pulling now would overwrite the local copy of edits not sent yet.
      if (await _hasUnsent()) return SyncResult.failed;
      await _serial(() => Future.wait([
            _syncSongs(),
            _syncSetlistsAndJoins(),
            _syncProfilesAndSchedule(),
            _syncDevotions(),
            _syncPrayerRequests(),
            _syncAnnouncements(),
          ]));
      return SyncResult.ok;
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('Sync failed: $e\n$st');
      }
      return SyncResult.failed;
    } finally {
      _syncing = false;
    }
  }

  Future<void> _syncSongs() async {
    final rows = await supabase
        .from('songs')
        .select(
          'id, title, artist, original_key, bpm, tags, chordpro_body, reference_url, updated_at',
        );
    final companions = (rows as List).map((r) {
      final m = r as Map<String, dynamic>;
      final tags = (m['tags'] as List?)?.cast<String>() ?? const <String>[];
      return SongsCompanion.insert(
        id: m['id'] as String,
        title: m['title'] as String,
        artist: Value(m['artist'] as String?),
        originalKey: Value(m['original_key'] as String?),
        bpm: Value(m['bpm'] as int?),
        tagsCsv: Value(tags.join(',')),
        chordproBody: Value((m['chordpro_body'] as String?) ?? ''),
        referenceUrl: Value(m['reference_url'] as String?),
        updatedAt: DateTime.parse(m['updated_at'] as String),
      );
    }).toList();
    await _db.replaceAll(_db.songs, companions);
  }

  Future<void> _syncSetlistsAndJoins() async {
    // Pull a bounded window of PAST setlists too (not just upcoming) so the
    // history is browsable/openable offline, matching the web app.
    final cutoff = ymd(startOfToday().subtract(const Duration(days: 90)));
    final rows = await supabase
        .from('setlists')
        .select(
          'id, service_date, theme, notes, setlist_songs(setlist_id, song_id, played_in_key, position)',
        )
        .gte('service_date', cutoff)
        .order('service_date');

    final setlistCompanions = <SetlistsCompanion>[];
    final perSetlistSongs = <String, List<SetlistSongsCompanion>>{};

    for (final r in rows as List) {
      final m = r as Map<String, dynamic>;
      final id = m['id'] as String;
      setlistCompanions.add(
        SetlistsCompanion.insert(
          id: id,
          serviceDate: DateTime.parse(m['service_date'] as String),
          theme: Value(m['theme'] as String?),
          notes: Value(m['notes'] as String?),
        ),
      );
      final joins = (m['setlist_songs'] as List?) ?? const [];
      perSetlistSongs[id] = joins.map((j) {
        final jm = j as Map<String, dynamic>;
        return SetlistSongsCompanion.insert(
          setlistId: jm['setlist_id'] as String,
          songId: jm['song_id'] as String,
          playedInKey: Value(jm['played_in_key'] as String?),
          position: jm['position'] as int,
        );
      }).toList();
    }

    await _db.replaceAll(_db.setlists, setlistCompanions);
    for (final entry in perSetlistSongs.entries) {
      await _db.replaceSetlistSongs(entry.key, entry.value);
    }
  }

  Future<void> _syncProfilesAndSchedule() async {
    final cutoff = ymd(startOfToday());

    final results = await Future.wait([
      supabase.from('profiles').select('id, display_name, role, instruments'),
      supabase
          .from('schedule_assignments')
          .select('id, service_date, user_id, role, status')
          .gte('service_date', cutoff)
          .order('service_date'),
      supabase.from('unavailable_dates').select('user_id, day').gte('day', cutoff),
    ]);

    final profileRows = (results[0] as List).map((r) {
      final m = r as Map<String, dynamic>;
      return ProfilesCompanion.insert(
        id: m['id'] as String,
        displayName: m['display_name'] as String,
        role: Value((m['role'] as String?) ?? 'member'),
        instrumentsCsv: Value((m['instruments'] as List? ?? const []).join(',')),
      );
    }).toList();
    await _db.replaceAll(_db.profiles, profileRows);

    final assignmentRows = (results[1] as List).map((r) {
      final m = r as Map<String, dynamic>;
      return ScheduleAssignmentsCompanion.insert(
        id: m['id'] as String,
        serviceDate: DateTime.parse(m['service_date'] as String),
        userId: m['user_id'] as String,
        role: m['role'] as String,
        status: Value(m['status'] as String),
      );
    }).toList();
    await _db.replaceUpcomingAssignments(assignmentRows);

    await _db.replaceAll(_db.unavailableDates, [
      for (final m in (results[2] as List).cast<Map<String, dynamic>>())
        UnavailableDatesCompanion.insert(
            userId: m['user_id'] as String, day: m['day'] as String),
    ]);
  }

  Future<void> _syncDevotions() async {
    final rows = await supabase
        .from('devotions')
        .select('id, title, body, scripture_ref, published_at')
        .order('published_at', ascending: false)
        .limit(50);
    final companions = (rows as List).map((r) {
      final m = r as Map<String, dynamic>;
      return DevotionsCompanion.insert(
        id: m['id'] as String,
        title: m['title'] as String,
        body: m['body'] as String,
        scriptureRef: Value(m['scripture_ref'] as String?),
        publishedAt: DateTime.parse(m['published_at'] as String),
      );
    }).toList();
    await _db.replaceAll(_db.devotions, companions);
  }

  Future<void> _syncPrayerRequests() async {
    final rows = await supabase
        .from('prayer_requests')
        .select(
          'id, author_id, body, is_answered, created_at, profiles(display_name)',
        )
        .order('created_at', ascending: false)
        .limit(100);
    final companions = (rows as List).map((r) {
      final m = r as Map<String, dynamic>;
      final author = m['profiles'] as Map<String, dynamic>?;
      return PrayerRequestsCompanion.insert(
        id: m['id'] as String,
        authorId: Value(m['author_id'] as String?),
        authorName: Value(author?['display_name'] as String?),
        body: m['body'] as String,
        isAnswered: Value((m['is_answered'] as bool?) ?? false),
        createdAt: DateTime.parse(m['created_at'] as String),
      );
    }).toList();
    await _db.replaceAll(_db.prayerRequests, companions);
  }

  Future<void> _syncAnnouncements() async {
    final rows = await supabase
        .from('announcements')
        .select('id, title, body, pinned, created_at')
        .order('created_at', ascending: false)
        .limit(50);
    final companions = (rows as List).map((r) {
      final m = r as Map<String, dynamic>;
      return AnnouncementsCompanion.insert(
        id: m['id'] as String,
        title: m['title'] as String,
        body: m['body'] as String,
        pinned: Value((m['pinned'] as bool?) ?? false),
        createdAt: DateTime.parse(m['created_at'] as String),
      );
    }).toList();
    await _db.replaceAll(_db.announcements, companions);
  }

  /// Runs [op]; on failure logs in debug and returns null.
  Future<T?> _guard<T>(String label, Future<T> Function() op) async {
    try {
      return await op();
    } catch (e, st) {
      if (kDebugMode) debugPrint('$label failed: $e\n$st');
      return null;
    }
  }

  /// Adds a row and re-pulls its cache. Returns the row's id, null on failure.
  /// [formId] belongs to the open form: when the reply to a first try got lost,
  /// sending the same again can't add another. Different text is a new row, so
  /// it never replaces the first.
  Future<String?> _create(
    String label,
    String table,
    String formId,
    Map<String, dynamic> Function(String uid) row,
    Future<void> Function() resync,
  ) async {
    final user = supabase.auth.currentUser;
    if (user == null) return null;
    return _guard(label, () async {
      final values = row(user.id);
      final id = const Uuid().v5(formId, jsonEncode(values));
      await supabase.from(table).upsert({'id': id, ...values});
      await _guard('$label re-pull', () => _serial(resync));
      return id;
    });
  }

  /// A server write followed by a re-pull of the affected cache. False if the
  /// write fails.
  Future<bool> _write(
    String label,
    Future<void> Function() op,
    Future<void> Function() resync,
  ) async =>
      await _guard(label, () async {
        await op();
        await _guard('$label re-pull', () => _serial(resync));
        return true;
      }) ??
      false;

  Future<List<PendingWrite>> _loadQueue([String key = _kQueue]) async {
    final raw = (await SharedPreferences.getInstance()).getString(key);
    if (raw == null) return [];
    return [
      for (final j in jsonDecode(raw) as List)
        PendingWrite.fromJson(j as Map<String, dynamic>),
    ];
  }

  Future<void> _store(String key, List<PendingWrite> q) async =>
      (await SharedPreferences.getInstance())
          .setString(key, jsonEncode([for (final w in q) w.toJson()]));

  Future<void> _saveQueue(List<PendingWrite> q) async {
    await _store(_kQueue, q);
    await _count(q);
  }

  /// What the signed-in person typed in an offline edit of this song that the
  /// server then refused, by column. The edit form offers it back.
  Future<Map<String, dynamic>?> refusedSongEdit(String id) async =>
      (await _mine(await _loadQueue(_kRefused)))
          .where((w) => w.match['id'] == id)
          .firstOrNull
          ?.values;

  /// Keeps [w] as that song's refused edit, or with null forgets it.
  Future<void> _setRefused(Object id, PendingWrite? w) async {
    final uid = await _userId();
    await _store(_kRefused, [
      for (final r in await _loadQueue(_kRefused))
        if (r.match['id'] != id || r.owner != uid) r,
      ?w,
    ]);
  }

  /// The signed-in person's part of [q]; someone else's waits for their login.
  Future<List<PendingWrite>> _mine(List<PendingWrite> q) async {
    final uid = await _userId();
    return [for (final w in q) if (uid != null && w.owner == uid) w];
  }

  Future<bool> _hasUnsent() async => (await _mine(await _loadQueue())).isNotEmpty;

  Future<void> _count(List<PendingWrite> q) async =>
      pendingCount.value = (await _mine(q)).length;

  /// Sends queued writes in order. Stops at the first temporary failure
  /// (the rest stay queued); a write the server rejects (RLS, row since deleted)
  /// is dropped so it can't block the queue forever.
  Future<void> _flushQueue() async {
    final q = await _loadQueue();
    await _count(q); // someone else may have signed in since
    if (q.isEmpty || !_hasSession) return;
    for (final w in await _mine(q)) {
      try {
        await w.run();
      } catch (e, st) {
        // A login ended on the server surfaces here; the rest would go out
        // signed out and be refused. They wait for the next sign-in.
        if (isRetryable(e) || e is AuthException || !_hasSession) break;
        if (kDebugMode) debugPrint('Dropped queued ${w.toJson()}: $e\n$st');
        if (w.table == 'songs' && w.kind == 'update') await _setRefused(w.match['id']!, w);
        // Already there: an earlier try got through but its reply was lost.
        if (!(e is PostgrestException && e.code == '23505')) rejectedCount.value++;
      }
      q.remove(w);
      await _saveQueue(q);
    }
  }

  /// Shows a queued delete right away. Local tables and key columns carry the
  /// server's names.
  Future<void> _deleteLocally(PendingWrite w) async {
    await _db.customUpdate(
      'DELETE FROM ${w.table} WHERE ${w.match.keys.map((c) => '$c = ?').join(' AND ')}',
      variables: [for (final v in w.match.values) Variable(v)],
      updates: {_db.allTables.firstWhere((t) => t.actualTableName == w.table)},
      updateKind: UpdateKind.delete,
    );
  }

  /// Sends [writes] in order, then re-pulls the affected cache. Offline (no
  /// session, or a network failure part-way) the remaining writes are queued
  /// for the next sync and this still returns true — the change is saved.
  /// False when the server rejects the write, or it can't be queued because
  /// nobody is known to be signed in. [applyLocally] mirrors an
  /// insert or update into the cache, so it shows and the next edit
  /// starts from it.
  Future<bool> _send(
    String label,
    List<PendingWrite> writes,
    Future<void> Function() resync, {
    Future<void> Function()? applyLocally,
  }) async {
    var i = 0;
    if (_hasSession) {
      await _serial(_flushQueue); // keep queued writes ahead of this one
      if (!await _hasUnsent()) {
        try {
          for (; i < writes.length; i++) {
            try {
              await writes[i].run();
            } on PostgrestException catch (e) {
              // Someone put the same row there first, and it holds nothing more.
              if (e.code != '23505' ||
                  !const {'unavailable_dates', 'schedule_assignments'}.contains(writes[i].table)) {
                rethrow;
              }
            }
          }
        } catch (e, st) {
          if (!isNetworkError(e)) {
            if (kDebugMode) debugPrint('$label failed: $e\n$st');
            // A partial multi-row write (reorder) — show the server's truth.
            await _guard('$label re-pull', () => _serial(resync));
            return false;
          }
        }
        if (i == writes.length) {
          // First locally: the connection may drop before the re-pull, and the
          // next edit starts from what the phone shows.
          await _serial(() async => applyLocally?.call());
          await _guard('$label re-pull', () => _serial(resync));
          return true;
        }
      }
    }
    final rest = writes.sublist(i);
    final uid = await _userId();
    if (uid == null) return false; // nobody to send it as later
    await _serial(() async {
      await _saveQueue([...await _loadQueue(), for (final w in rest) w..owner = uid]);
      for (final w in rest) {
        if (w.kind == 'delete') await _deleteLocally(w);
      }
      await applyLocally?.call();
    });
    return true;
  }

  /// Before sign-out: send what we can, then drop the rest of this person's
  /// writes.
  Future<void> flushAndClearQueue() => _serial(() async {
        await _flushQueue();
        final q = await _loadQueue();
        final mine = await _mine(q);
        await _saveQueue([for (final w in q) if (!mine.contains(w)) w]);
        final uid = await _userId();
        await _store(_kRefused, [
          for (final w in await _loadQueue(_kRefused)) if (w.owner != uid) w,
        ]);
      });

  Future<String?> _userId() async =>
      supabase.auth.currentUser?.id ?? await offlineUserId();

  /// Queued inserts carry their own id, so sending one twice can't post it
  /// twice, and it can be deleted again before it was ever sent.
  static String newId() => const Uuid().v4();

  Future<String?> _nameOf(String uid) async =>
      (await _db.watchProfile(uid).first)?.displayName;

  /// Toggle "answered" on a prayer request. Author or leader per web RLS.
  Future<bool> setPrayerAnswered(String id, bool answered) => _send(
      'Set prayer answered',
      [PendingWrite.update('prayer_requests', {'is_answered': answered}, {'id': id})],
      _syncPrayerRequests,
      applyLocally: () =>
          (_db.update(_db.prayerRequests)..where((t) => t.id.equals(id)))
              .write(PrayerRequestsCompanion(isAnswered: Value(answered))));

  /// Delete a prayer request. Author or leader per web RLS.
  Future<bool> deletePrayerRequest(String id) => _send('Delete prayer',
      [PendingWrite.delete('prayer_requests', {'id': id})], _syncPrayerRequests);

  Future<bool> postPrayerRequest(String body) async {
    final uid = await _userId();
    if (uid == null) return false;
    final id = newId();
    return _send(
        'Post prayer',
        [
          PendingWrite.insert(
              'prayer_requests', {'id': id, 'author_id': uid, 'body': body}),
        ],
        _syncPrayerRequests,
        applyLocally: () async => _db.into(_db.prayerRequests).insertOnConflictUpdate(
              PrayerRequestsCompanion.insert(
                id: id,
                authorId: Value(uid),
                authorName: Value(await _nameOf(uid)),
                body: body,
                createdAt: DateTime.now(),
              ),
            ));
  }

  /// Leader-only — insert a new announcement and re-sync the feed.
  /// Returns the new row id on success, null on failure.
  Future<String?> postAnnouncement({
    required String formId,
    required String title,
    required String body,
    bool pinned = false,
  }) {
    return _create('Post announcement', 'announcements', formId, (uid) => {
      'author_id': uid,
      'title': title,
      'body': body,
      'pinned': pinned,
    }, _syncAnnouncements);
  }

  /// Toggle pin on an announcement. Leader-only via RLS.
  Future<bool> togglePinAnnouncement(String id, bool pinned) => _send(
      'Toggle pin',
      [PendingWrite.update('announcements', {'pinned': pinned}, {'id': id})],
      _syncAnnouncements,
      applyLocally: () =>
          (_db.update(_db.announcements)..where((t) => t.id.equals(id)))
              .write(AnnouncementsCompanion(pinned: Value(pinned))));

  /// Delete an announcement. Leader-only via RLS.
  Future<bool> deleteAnnouncement(String id) => _send('Delete announcement',
      [PendingWrite.delete('announcements', {'id': id})], _syncAnnouncements);

  // ── Devotions (leader writes) ──────────────────────────────────────
  Future<String?> postDevotion({
    required String formId,
    required String title,
    required String body,
    String? scriptureRef,
  }) {
    return _create('Post devotion', 'devotions', formId, (uid) => {
      'author_id': uid,
      'title': title,
      'body': body,
      if (scriptureRef != null && scriptureRef.isNotEmpty)
        'scripture_ref': scriptureRef,
    }, _syncDevotions);
  }

  Future<bool> deleteDevotion(String id) => _send('Delete devotion',
      [PendingWrite.delete('devotions', {'id': id})], _syncDevotions);

  // ── Songs (leader writes) ──────────────────────────────────────────
  Future<String?> createSong({
    required String formId,
    required String title,
    String? artist,
    String? originalKey,
    int? bpm,
    List<String> tags = const [],
    String chordproBody = '',
    String? referenceUrl,
  }) {
    return _create('Create song', 'songs', formId, (uid) => {
      'created_by': uid,
      'title': title,
      if (artist != null && artist.isNotEmpty) 'artist': artist,
      if (originalKey != null && originalKey.isNotEmpty)
        'original_key': originalKey,
      'bpm': ?bpm,
      'tags': tags,
      'chordpro_body': chordproBody,
      if (referenceUrl != null && referenceUrl.isNotEmpty)
        'reference_url': referenceUrl,
    }, _syncSongs);
  }

  /// [editedFrom] is the `updatedAt` of the version on screen when editing
  /// began. False if someone else has saved the song since.
  Future<bool> updateSong({
    required String id,
    required String title,
    String? artist,
    String? originalKey,
    int? bpm,
    List<String> tags = const [],
    String chordproBody = '',
    String? referenceUrl,
    DateTime? editedFrom,
  }) async {
    final now = DateTime.now();
    final cached = (await _db.watchSong(id).first)?.updatedAt;
    final from = editedFrom ?? cached;
    // Already known to be out of date: say so now, while the form is open.
    if (from != null && cached != null && !from.isAtSameMomentAs(cached)) return false;
    final ok = await _send(
          'Update song',
          [
            PendingWrite.update('songs', {
              'title': title,
              'artist': artist,
              'original_key': originalKey,
              'bpm': bpm,
              'tags': tags,
              'chordpro_body': chordproBody,
              'reference_url': referenceUrl,
              'updated_at': now.toUtc().toIso8601String(),
            }, {'id': id})
              // The cache keeps whole seconds.
              ..rowBefore =
                  from?.add(const Duration(seconds: 1)).toUtc().toIso8601String(),
          ],
          _syncSongs,
          applyLocally: () =>
              (_db.update(_db.songs)..where((t) => t.id.equals(id))).write(
                SongsCompanion(
                  title: Value(title),
                  artist: Value(artist),
                  originalKey: Value(originalKey),
                  bpm: Value(bpm),
                  tagsCsv: Value(tags.join(',')),
                  chordproBody: Value(chordproBody),
                  referenceUrl: Value(referenceUrl),
                  updatedAt: Value(now),
                ),
              ));
    if (ok) await _setRefused(id, null);
    return ok;
  }

  Future<bool> deleteSong(String id) =>
      _send('Delete song', [PendingWrite.delete('songs', {'id': id})], _syncSongs);

  // ── Setlists (leader writes) ───────────────────────────────────────
  Future<String?> createSetlist({
    required String formId,
    required DateTime serviceDate,
    String? theme,
    String? notes,
  }) {
    return _create('Create setlist', 'setlists', formId, (uid) => {
      'service_date': ymd(serviceDate),
      if (theme != null && theme.isNotEmpty) 'theme': theme,
      if (notes != null && notes.isNotEmpty) 'notes': notes,
      'leader_id': uid,
    }, _syncSetlistsAndJoins);
  }

  Future<bool> deleteSetlist(String id) => _send('Delete setlist',
      [PendingWrite.delete('setlists', {'id': id})], _syncSetlistsAndJoins);

  /// Appends [songId] after the setlist's current last song. The position is
  /// read from the server, not the local cache, so a teammate's unsynced add
  /// doesn't produce a duplicate position.
  Future<bool> addSongToSetlist(
    String setlistId,
    String songId, {
    String? playedInKey,
  }) =>
      _write('Add song to setlist', () async {
        final last = await supabase
            .from('setlist_songs')
            .select('position')
            .eq('setlist_id', setlistId)
            .order('position', ascending: false)
            .limit(1);
        final pos = last.isEmpty ? 1 : (last.first['position'] as int) + 1;
        // Already there when the reply to a first try got lost.
        await supabase.from('setlist_songs').upsert({
          'setlist_id': setlistId,
          'song_id': songId,
          'position': pos,
          if (playedInKey != null && playedInKey.isNotEmpty)
            'played_in_key': playedInKey,
        }, ignoreDuplicates: true);
      }, _syncSetlistsAndJoins);

  Future<bool> removeSongFromSetlist(String setlistId, String songId) =>
      _send(
          'Remove song from setlist',
          [
            PendingWrite.delete(
                'setlist_songs', {'setlist_id': setlistId, 'song_id': songId}),
          ],
          _syncSetlistsAndJoins);

  /// Update a setlist's date / theme / notes. Leader-only via RLS.
  Future<bool> updateSetlist({
    required String id,
    required DateTime serviceDate,
    String? theme,
    String? notes,
  }) =>
      _send(
          'Update setlist',
          [
            PendingWrite.update('setlists', {
              'service_date': ymd(serviceDate),
              'theme': (theme != null && theme.isNotEmpty) ? theme : null,
              'notes': (notes != null && notes.isNotEmpty) ? notes : null,
            }, {'id': id}),
          ],
          _syncSetlistsAndJoins,
          applyLocally: () =>
              (_db.update(_db.setlists)..where((t) => t.id.equals(id))).write(
                SetlistsCompanion(
                  serviceDate: Value(serviceDate),
                  theme: Value(theme),
                  notes: Value(notes),
                ),
              ));

  /// Rewrite the `position` column for every song in a setlist to match the
  /// given order. Mirrors the web drag-to-reorder. Leader-only via RLS.
  Future<bool> reorderSetlistSongs(
    String setlistId,
    List<String> orderedSongIds,
  ) =>
      // ponytail: one update per row, not atomic — a rejected row leaves a
      // partial order (a dropped connection queues the rest). Upgrade path: a
      // reorder RPC in Postgres.
      _send(
          'Reorder setlist',
          [
            for (var i = 0; i < orderedSongIds.length; i++)
              PendingWrite.update('setlist_songs', {'position': i},
                  {'setlist_id': setlistId, 'song_id': orderedSongIds[i]}),
          ],
          _syncSetlistsAndJoins,
          applyLocally: () => _db.batch((b) {
                for (final (i, songId) in orderedSongIds.indexed) {
                  b.update(
                    _db.setlistSongs,
                    SetlistSongsCompanion(position: Value(i)),
                    where: (t) =>
                        t.setlistId.equals(setlistId) & t.songId.equals(songId),
                  );
                }
              }));

  /// Leader-only — create a public share link for a song or setlist and return
  /// its token (the DB generates it). Mirrors the web createShareLink.
  Future<String?> createShareLink({
    required String resourceType, // 'song' | 'setlist'
    required String resourceId,
  }) async {
    final user = supabase.auth.currentUser;
    if (user == null) return null;
    return _guard<String?>('Create share link', () async {
      final row = await supabase
          .from('share_links')
          .insert({
            'resource_type': resourceType,
            'resource_id': resourceId,
            'created_by': user.id,
          })
          .select('token')
          .single();
      return row['token'] as String?;
    });
  }

  // ── Schedule (leader writes) ───────────────────────────────────────
  Future<bool> assignToSchedule({
    required DateTime serviceDate,
    required String userId,
    required String role,
  }) {
    final id = newId();
    return _send(
          'Assign schedule',
          [
            PendingWrite.insert('schedule_assignments', {
              'id': id,
              'service_date': ymd(serviceDate),
              'user_id': userId,
              'role': role,
            }),
          ],
          _syncProfilesAndSchedule,
          applyLocally: () => _db.into(_db.scheduleAssignments).insertOnConflictUpdate(
                ScheduleAssignmentsCompanion.insert(
                  id: id,
                  serviceDate: serviceDate,
                  userId: userId,
                  role: role,
                ),
              ));
  }

  Future<bool> unassignSchedule(String id) => _send('Unassign',
      [PendingWrite.delete('schedule_assignments', {'id': id})],
      _syncProfilesAndSchedule);

  // ── Your own answers and dates away ───────────────────────────────
  /// Says yes or no to every assignment in [ids] (someone's roles on one day).
  Future<bool> respond(List<String> ids, {required bool yes}) {
    final answer = yes ? 'accepted' : 'declined';
    return _send(
        'Answer',
        [
          for (final id in ids)
            PendingWrite.rpc('respond_to_assignment', {'assignment': id, 'answer': answer}),
        ],
        _syncProfilesAndSchedule,
        applyLocally: () => (_db.update(_db.scheduleAssignments)..where((t) => t.id.isIn(ids)))
            .write(ScheduleAssignmentsCompanion(status: Value(answer))));
  }

  Future<bool> addAway(DateTime date) async {
    final uid = await _userId();
    if (uid == null) return false;
    final day = ymd(date);
    return _send(
        'Add date away',
        [PendingWrite.insert('unavailable_dates', {'user_id': uid, 'day': day})],
        _syncProfilesAndSchedule,
        applyLocally: () => _db
            .into(_db.unavailableDates)
            .insertOnConflictUpdate(UnavailableDatesCompanion.insert(userId: uid, day: day)));
  }

  Future<bool> removeAway(String day) async {
    final uid = await _userId();
    if (uid == null) return false;
    return _send(
        'Remove date away',
        [PendingWrite.delete('unavailable_dates', {'user_id': uid, 'day': day})],
        _syncProfilesAndSchedule);
  }

  // ── Song notes ────────────────────────────────────────────────────
  /// Pulls every note for one song. Called on-demand when the song detail
  /// screen opens; not part of the global startup sync (would scale badly).
  Future<void> syncSongNotes(String songId) async {
    if (!_hasSession || await _hasUnsent()) return;
    try {
      final rows = await supabase
          .from('song_notes')
          .select(
            'id, song_id, author_id, body, created_at, profiles(display_name)',
          )
          .eq('song_id', songId)
          .order('created_at', ascending: false)
          .retry(count: 1); // loads once per visit, not in the 30 s sync
      final companions = (rows as List).map((r) {
        final m = r as Map<String, dynamic>;
        final author = m['profiles'] as Map<String, dynamic>?;
        return SongNotesCompanion.insert(
          id: m['id'] as String,
          songId: m['song_id'] as String,
          authorId: Value(m['author_id'] as String?),
          authorName: Value(author?['display_name'] as String?),
          body: m['body'] as String,
          createdAt: DateTime.parse(m['created_at'] as String),
        );
      }).toList();
      await _db.replaceSongNotes(songId, companions);
    } catch (e, st) {
      if (kDebugMode) debugPrint('Sync song notes failed: $e\n$st');
    }
  }

  Future<bool> postSongNote(String songId, String body) async {
    final uid = await _userId();
    if (uid == null) return false;
    final id = newId();
    return _send(
        'Post song note',
        [
          PendingWrite.insert('song_notes',
              {'id': id, 'song_id': songId, 'author_id': uid, 'body': body}),
        ],
        () => syncSongNotes(songId),
        applyLocally: () async => _db.into(_db.songNotes).insertOnConflictUpdate(
              SongNotesCompanion.insert(
                id: id,
                songId: songId,
                authorId: Value(uid),
                authorName: Value(await _nameOf(uid)),
                body: body,
                createdAt: DateTime.now(),
              ),
            ));
  }

  Future<bool> deleteSongNote(String songId, String id) => _send(
      'Delete song note',
      [PendingWrite.delete('song_notes', {'id': id})],
      () => syncSongNotes(songId));

  // ── Profile (self-update) ─────────────────────────────────────────
  /// Not in the local cache, so read from the server. Null when offline.
  Future<List<String>?> myInstruments() async {
    final uid = supabase.auth.currentUser?.id;
    if (uid == null) return null;
    return _guard<List<String>?>('Load instruments', () async {
      final row = await supabase
          .from('profiles')
          .select('instruments')
          .eq('id', uid)
          .single()
          .timeout(const Duration(seconds: 5));
      return (row['instruments'] as List).cast<String>();
    });
  }

  Future<bool> updateMyProfile({
    required String displayName,
    List<String>? instruments,
  }) async {
    final uid = await _userId();
    if (uid == null) return false;
    return _send(
        'Update profile',
        [
          PendingWrite.update('profiles', {
            'display_name': displayName,
            'instruments': ?instruments,
          }, {'id': uid}),
        ],
        _syncProfilesAndSchedule,
        applyLocally: () =>
            (_db.update(_db.profiles)..where((t) => t.id.equals(uid)))
                .write(ProfilesCompanion(
                  displayName: Value(displayName),
                  instrumentsCsv:
                      instruments == null ? const Value.absent() : Value(instruments.join(',')),
                )));
  }

  /// Leader-only bulk insert. Returns (added, skipped) on success or null
  /// on failure. Skips by case-insensitive title match when [skipExisting]
  /// is true. Each row brings its own id, so a repeat can't add it twice.
  Future<({int added, int skipped})?> bulkInsertSongs(
    List<Map<String, dynamic>> rows, {
    bool skipExisting = true,
  }) async {
    final user = supabase.auth.currentUser;
    if (user == null) return null;
    return _guard('Bulk insert', () async {
      var toInsert = rows;
      var skipped = 0;
      if (skipExisting && rows.isNotEmpty) {
        // Case-insensitive, so fetch every title (a team library is small)
        // rather than an exact-match IN filter. Also skips repeats within
        // the paste itself.
        final existing = await supabase.from('songs').select('title');
        final have = (existing as List)
            .map((s) => (s as Map<String, dynamic>)['title']
                .toString()
                .toLowerCase())
            .toSet();
        final before = toInsert.length;
        toInsert = toInsert
            .where((r) => have.add(r['title'].toString().toLowerCase()))
            .toList();
        skipped = before - toInsert.length;
      }
      if (toInsert.isNotEmpty) {
        final stamped = toInsert
            .map((r) => {...r, 'created_by': user.id})
            .toList();
        await supabase.from('songs').upsert(stamped, ignoreDuplicates: true);
      }
      await _guard('Bulk insert re-pull', () => _serial(_syncSongs));
      return (added: toInsert.length, skipped: skipped);
    });
  }

  /// Leader-only — change another member's role between 'leader' / 'member'.
  Future<bool> setMemberRole(String userId, String role) => _send(
      'Set member role',
      [PendingWrite.update('profiles', {'role': role}, {'id': userId})],
      _syncProfilesAndSchedule,
      applyLocally: () =>
          (_db.update(_db.profiles)..where((t) => t.id.equals(userId)))
              .write(ProfilesCompanion(role: Value(role))));
}

enum SyncResult { ok, skipped, failed }
