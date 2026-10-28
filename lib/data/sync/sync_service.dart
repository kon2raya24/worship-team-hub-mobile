import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/supabase_client.dart';
import '../db/app_db.dart';

final appDbProvider = Provider<AppDb>((ref) {
  final db = AppDb();
  ref.onDispose(db.close);
  return db;
});

final syncServiceProvider = Provider<SyncService>((ref) {
  return SyncService(ref.read(appDbProvider));
});

/// Pulls songs + upcoming setlists from Supabase and writes them into Drift.
/// Last-write-wins; the local cache is treated as a read-through mirror.
class SyncService {
  SyncService(this._db);

  final AppDb _db;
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
    _syncing = true;
    try {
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
      supabase.from('profiles').select('id, display_name, role'),
      supabase
          .from('schedule_assignments')
          .select('id, service_date, user_id, role')
          .gte('service_date', cutoff)
          .order('service_date'),
    ]);

    final profileRows = (results[0] as List).map((r) {
      final m = r as Map<String, dynamic>;
      return ProfilesCompanion.insert(
        id: m['id'] as String,
        displayName: m['display_name'] as String,
        role: Value((m['role'] as String?) ?? 'member'),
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
      );
    }).toList();
    await _db.replaceUpcomingAssignments(assignmentRows);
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

  /// A server write followed by a re-pull of the affected cache. False on any
  /// failure (including the re-pull).
  Future<bool> _write(
    String label,
    Future<void> Function() op,
    Future<void> Function() resync,
  ) async =>
      await _guard(label, () async {
        await op();
        await _serial(resync);
        return true;
      }) ??
      false;

  /// Toggle "answered" on a prayer request. Author or leader per web RLS.
  Future<bool> setPrayerAnswered(String id, bool answered) => _write(
      'Set prayer answered',
      () => supabase
          .from('prayer_requests')
          .update({'is_answered': answered}).eq('id', id),
      _syncPrayerRequests);

  /// Delete a prayer request. Author or leader per web RLS.
  Future<bool> deletePrayerRequest(String id) => _write('Delete prayer',
      () => supabase.from('prayer_requests').delete().eq('id', id),
      _syncPrayerRequests);

  Future<bool> postPrayerRequest(String body) async {
    final user = supabase.auth.currentUser;
    if (user == null) return false;
    return _write(
        'Post prayer',
        () => supabase
            .from('prayer_requests')
            .insert({'author_id': user.id, 'body': body}),
        _syncPrayerRequests);
  }

  /// Leader-only — insert a new announcement and re-sync the feed.
  /// Returns the new row id on success, null on failure.
  Future<String?> postAnnouncement({
    required String title,
    required String body,
    bool pinned = false,
  }) async {
    final user = supabase.auth.currentUser;
    if (user == null) return null;
    return _guard<String?>('Post announcement', () async {
      final inserted = await supabase
          .from('announcements')
          .insert({
            'author_id': user.id,
            'title': title,
            'body': body,
            'pinned': pinned,
          })
          .select('id')
          .single();
      await _serial(_syncAnnouncements);
      return inserted['id'] as String?;
    });
  }

  /// Toggle pin on an announcement. Leader-only via RLS.
  Future<bool> togglePinAnnouncement(String id, bool pinned) => _write(
      'Toggle pin',
      () => supabase
          .from('announcements')
          .update({'pinned': pinned}).eq('id', id),
      _syncAnnouncements);

  /// Delete an announcement. Leader-only via RLS.
  Future<bool> deleteAnnouncement(String id) => _write('Delete announcement',
      () => supabase.from('announcements').delete().eq('id', id),
      _syncAnnouncements);

  // ── Devotions (leader writes) ──────────────────────────────────────
  Future<String?> postDevotion({
    required String title,
    required String body,
    String? scriptureRef,
  }) async {
    final user = supabase.auth.currentUser;
    if (user == null) return null;
    return _guard<String?>('Post devotion', () async {
      final row = await supabase
          .from('devotions')
          .insert({
            'author_id': user.id,
            'title': title,
            'body': body,
            if (scriptureRef != null && scriptureRef.isNotEmpty)
              'scripture_ref': scriptureRef,
          })
          .select('id')
          .single();
      await _serial(_syncDevotions);
      return row['id'] as String?;
    });
  }

  Future<bool> deleteDevotion(String id) => _write('Delete devotion',
      () => supabase.from('devotions').delete().eq('id', id), _syncDevotions);

  // ── Songs (leader writes) ──────────────────────────────────────────
  Future<String?> createSong({
    required String title,
    String? artist,
    String? originalKey,
    int? bpm,
    List<String> tags = const [],
    String chordproBody = '',
    String? referenceUrl,
  }) async {
    final user = supabase.auth.currentUser;
    if (user == null) return null;
    return _guard<String?>('Create song', () async {
      final row = await supabase
          .from('songs')
          .insert({
            'created_by': user.id,
            'title': title,
            if (artist != null && artist.isNotEmpty) 'artist': artist,
            if (originalKey != null && originalKey.isNotEmpty)
              'original_key': originalKey,
            if (bpm != null) 'bpm': bpm,
            'tags': tags,
            'chordpro_body': chordproBody,
            if (referenceUrl != null && referenceUrl.isNotEmpty)
              'reference_url': referenceUrl,
          })
          .select('id')
          .single();
      await _serial(_syncSongs);
      return row['id'] as String?;
    });
  }

  Future<bool> updateSong({
    required String id,
    required String title,
    String? artist,
    String? originalKey,
    int? bpm,
    List<String> tags = const [],
    String chordproBody = '',
    String? referenceUrl,
  }) =>
      _write(
          'Update song',
          () => supabase.from('songs').update({
                'title': title,
                'artist': artist,
                'original_key': originalKey,
                'bpm': bpm,
                'tags': tags,
                'chordpro_body': chordproBody,
                'reference_url': referenceUrl,
                'updated_at': DateTime.now().toUtc().toIso8601String(),
              }).eq('id', id),
          _syncSongs);

  Future<bool> deleteSong(String id) => _write('Delete song',
      () => supabase.from('songs').delete().eq('id', id), _syncSongs);

  // ── Setlists (leader writes) ───────────────────────────────────────
  Future<String?> createSetlist({
    required DateTime serviceDate,
    String? theme,
    String? notes,
  }) async {
    final user = supabase.auth.currentUser;
    if (user == null) return null;
    return _guard<String?>('Create setlist', () async {
      final row = await supabase
          .from('setlists')
          .insert({
            'service_date': ymd(serviceDate),
            if (theme != null && theme.isNotEmpty) 'theme': theme,
            if (notes != null && notes.isNotEmpty) 'notes': notes,
            'leader_id': user.id,
          })
          .select('id')
          .single();
      await _serial(_syncSetlistsAndJoins);
      return row['id'] as String?;
    });
  }

  Future<bool> deleteSetlist(String id) => _write('Delete setlist',
      () => supabase.from('setlists').delete().eq('id', id),
      _syncSetlistsAndJoins);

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
        await supabase.from('setlist_songs').insert({
          'setlist_id': setlistId,
          'song_id': songId,
          'position': pos,
          if (playedInKey != null && playedInKey.isNotEmpty)
            'played_in_key': playedInKey,
        });
      }, _syncSetlistsAndJoins);

  Future<bool> removeSongFromSetlist(String setlistId, String songId) =>
      _write(
          'Remove song from setlist',
          () => supabase
              .from('setlist_songs')
              .delete()
              .eq('setlist_id', setlistId)
              .eq('song_id', songId),
          _syncSetlistsAndJoins);

  /// Update a setlist's date / theme / notes. Leader-only via RLS.
  Future<bool> updateSetlist({
    required String id,
    required DateTime serviceDate,
    String? theme,
    String? notes,
  }) =>
      _write(
          'Update setlist',
          () => supabase.from('setlists').update({
                'service_date': ymd(serviceDate),
                'theme': (theme != null && theme.isNotEmpty) ? theme : null,
                'notes': (notes != null && notes.isNotEmpty) ? notes : null,
              }).eq('id', id),
          _syncSetlistsAndJoins);

  /// Rewrite the `position` column for every song in a setlist to match the
  /// given order. Mirrors the web drag-to-reorder. Leader-only via RLS.
  Future<bool> reorderSetlistSongs(
    String setlistId,
    List<String> orderedSongIds,
  ) =>
      _write('Reorder setlist', () async {
        // ponytail: one update per row, not atomic — a dropped connection
        // leaves a partial order. Upgrade path: a reorder RPC in Postgres.
        try {
          for (var i = 0; i < orderedSongIds.length; i++) {
            await supabase
                .from('setlist_songs')
                .update({'position': i})
                .eq('setlist_id', setlistId)
                .eq('song_id', orderedSongIds[i]);
          }
        } catch (_) {
          // Show the server's actual (possibly partial) order, not the
          // optimistic one.
          await _serial(_syncSetlistsAndJoins);
          rethrow;
        }
      }, _syncSetlistsAndJoins);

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
  }) =>
      _write(
          'Assign schedule',
          () => supabase.from('schedule_assignments').insert({
                'service_date': ymd(serviceDate),
                'user_id': userId,
                'role': role,
              }),
          _syncProfilesAndSchedule);

  Future<bool> unassignSchedule(String id) => _write('Unassign',
      () => supabase.from('schedule_assignments').delete().eq('id', id),
      _syncProfilesAndSchedule);

  // ── Song notes ────────────────────────────────────────────────────
  /// Pulls every note for one song. Called on-demand when the song detail
  /// screen opens; not part of the global startup sync (would scale badly).
  Future<void> syncSongNotes(String songId) async {
    if (!_hasSession) return;
    try {
      final rows = await supabase
          .from('song_notes')
          .select(
            'id, song_id, author_id, body, created_at, profiles(display_name)',
          )
          .eq('song_id', songId)
          .order('created_at', ascending: false);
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
    final user = supabase.auth.currentUser;
    if (user == null) return false;
    return _write(
        'Post song note',
        () => supabase
            .from('song_notes')
            .insert({'song_id': songId, 'author_id': user.id, 'body': body}),
        () => syncSongNotes(songId));
  }

  Future<bool> deleteSongNote(String songId, String id) => _write(
      'Delete song note',
      () => supabase.from('song_notes').delete().eq('id', id),
      () => syncSongNotes(songId));

  // ── Profile (self-update) ─────────────────────────────────────────
  Future<bool> updateMyProfile({
    required String displayName,
    List<String>? instruments,
  }) async {
    final user = supabase.auth.currentUser;
    if (user == null) return false;
    return _write(
        'Update profile',
        () => supabase.from('profiles').update({
              'display_name': displayName,
              if (instruments != null) 'instruments': instruments,
            }).eq('id', user.id),
        _syncProfilesAndSchedule);
  }

  /// Leader-only bulk insert. Returns (added, skipped) on success or null
  /// on failure. Skips by case-insensitive title match when [skipExisting]
  /// is true.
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
        await supabase.from('songs').insert(stamped);
      }
      await _serial(_syncSongs);
      return (added: toInsert.length, skipped: skipped);
    });
  }

  /// Leader-only — change another member's role between 'leader' / 'member'.
  Future<bool> setMemberRole(String userId, String role) => _write(
      'Set member role',
      () => supabase.from('profiles').update({'role': role}).eq('id', userId),
      _syncProfilesAndSchedule);
}

enum SyncResult { ok, skipped, failed }
