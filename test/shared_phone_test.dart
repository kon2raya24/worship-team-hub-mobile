import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:worship_team_hub/data/db/app_db.dart';
import 'package:worship_team_hub/data/sync/sync_service.dart';

import 'support/fake_session.dart';

/// Offline changes on a phone two people use, against a fake server.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDb db;
  late SyncService sync;
  String? offlineUser;
  final sent = <String>[];
  var reply = (http.Request r) => http.Response('[]', 200, request: r);
  http.Response Function(http.Request)? songs; // answers reads of songs too

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await Supabase.initialize(
      url: 'http://localhost:1',
      publishableKey: 'k',
      debug: false,
      httpClient: MockClient((r) async {
        if (songs != null && r.url.path.endsWith('/songs')) return songs!(r);
        if (r.method != 'GET' && r.url.path.contains('/rest/')) {
          sent.add('${r.method} ${r.url.pathSegments.last}');
          return reply(r);
        }
        return http.Response('[]', 200, request: r);
      }),
      authOptions: const FlutterAuthClientOptions(
        localStorage: EmptyLocalStorage(),
        autoRefreshToken: false,
        detectSessionInUri: false,
      ),
    );
    db = AppDb.forTesting(NativeDatabase.memory());
    sync = SyncService(db, offlineUserId: () async => offlineUser);
  });
  tearDownAll(() => db.close());

  test('nothing is queued for an unknown person', () async {
    expect(await sync.updateSong(id: 's', title: 'x'), isFalse);
    offlineUser = 'a';
    expect(sync.pendingCount.value, 0);
  });

  test('offline changes show at once', () async {
    await db.replaceAll(db.songs, [
      SongsCompanion.insert(id: 's', title: 'S', updatedAt: DateTime(2026)),
    ]);
    await db.replaceSetlistSongs('l', [
      SetlistSongsCompanion.insert(setlistId: 'l', songId: 's', position: 0),
    ]);
    expect(await sync.removeSongFromSetlist('l', 's'), isTrue);
    expect(await db.getSetlistSongs('l'), isEmpty);

    await sync.postPrayerRequest('for A');
    await sync.postPrayerRequest('oops');
    final posted = await db.watchPrayerRequests().first;
    expect(posted.map((p) => p.body).toSet(), {'for A', 'oops'});
    await sync.setPrayerAnswered(posted.first.id, true);
    await sync.deletePrayerRequest(posted.firstWhere((p) => p.body == 'oops').id);
    expect((await db.watchPrayerRequests().first).single.body, 'for A');

    await sync.postSongNote('s', 'slow intro');
    expect((await db.watchSongNotes('s').first).single.body, 'slow intro');
    await sync.assignToSchedule(serviceDate: DateTime(2099), userId: 'a', role: 'Keys');
    expect((await db.watchUpcomingAssignments().first).single.assignment.role, 'Keys');
    final mine = (await db.watchUpcomingAssignments().first).single.assignment;
    expect(mine.status, 'pending');
    await sync.respond([mine.id], yes: true);
    expect((await db.watchUpcomingAssignments().first).single.assignment.status, 'accepted');
    await sync.addAway(DateTime(2099, 1, 4));
    await sync.addAway(DateTime(2099, 1, 11));
    await sync.removeAway('2099-01-04');
    expect((await db.watchAway().first).map((r) => (r.userId, r.day)), [('a', '2099-01-11')]);
    expect(sync.pendingCount.value, 11);
  });

  test("they wait for their author's login, then go out in order", () async {
    offlineUser = 'b';
    await signIn('b');
    expect(await sync.syncAll(), SyncResult.ok, reason: "B isn't blocked by A's");
    expect(sent, isEmpty);
    expect(sync.pendingCount.value, 0);
    await sync.flushAndClearQueue(); // B signs out

    offlineUser = 'a';
    await signIn('a');
    // Row updated; everything else is accepted.
    reply = (r) => http.Response(r.method == 'PATCH' ? '[{"id":"x"}]' : '', 200, request: r);
    expect(await sync.syncAll(), SyncResult.ok);
    expect(sent, [
      'DELETE setlist_songs', 'POST prayer_requests', 'POST prayer_requests',
      'PATCH prayer_requests', 'DELETE prayer_requests', 'POST song_notes',
      'POST schedule_assignments', 'POST respond_to_assignment',
      'POST unavailable_dates', 'POST unavailable_dates', 'DELETE unavailable_dates',
    ]);
    expect(sync.rejectedCount.value, 0);
  });

  test('a lost edit is reported, a repeated insert is not', () async {
    sent.clear();
    reply = (r) => throw http.ClientException('offline');
    await sync.updateSong(id: 's', title: 'New');
    await sync.postPrayerRequest('sent twice');
    expect(sync.pendingCount.value, 2);
    reply = (r) => r.method == 'PATCH'
        ? http.Response('[]', 200, request: r) // the song is gone
        : http.Response('{"code":"23505","message":"duplicate key"}', 409, request: r);
    await sync.syncAll();
    expect(sync.pendingCount.value, 0);
    expect(sync.rejectedCount.value, 1);
  });

  test('a date away added on the website first counts as saved; other clashes do not', () async {
    reply = (r) => r.method == 'POST'
        ? http.Response('{"code":"23505","message":"duplicate key"}', 409, request: r)
        : http.Response('[]', 200, request: r);
    expect(await sync.addAway(DateTime(2099, 1, 4)), true);
    expect(await sync.postPrayerRequest('clash'), false);
  });

  test('a login ended on the server loses no edits', () async {
    sent.clear();
    reply = (r) => throw http.ClientException('offline');
    for (final body in ['one', 'two', 'three']) {
      await sync.postPrayerRequest(body);
    }
    reply = (r) => throw AuthApiException('Session gone', code: 'refresh_token_not_found');
    expect(await sync.syncAll(), SyncResult.failed);
    expect(sync.pendingCount.value, 3);
    expect(sync.rejectedCount.value, 1, reason: 'nothing new');

    await signIn('a');
    reply = (r) => http.Response('', 201, request: r);
    await sync.syncAll();
    expect(sync.pendingCount.value, 0);
  });

  group('song edits and the server\'s newer version', () {
    late Map<String, String> row; // the song on the server
    var loseReply = false;

    setUp(() async {
      sent.clear();
      loseReply = false;
      row = {'id': 's', 'title': 'S', 'updated_at': '2026-05-01T09:00:00.250Z'};
      await db.replaceAll(db.songs, [
        SongsCompanion.insert(id: 's', title: 'S', updatedAt: DateTime.utc(2026, 5, 1, 9)),
      ]);
    });

    tearDown(() => songs = null);

    http.Response offline(http.Request r) => throw http.ClientException('offline');
    http.Response server(http.Request r) {
      final at = DateTime.parse(row['updated_at']!);
      final hit = (r.url.queryParametersAll['updated_at'] ?? []).every((f) {
        final dot = f.indexOf('.');
        final t = DateTime.parse(f.substring(dot + 1));
        return switch (f.substring(0, dot)) {
          'lt' => at.isBefore(t),
          'gte' => !at.isBefore(t),
          _ => at.isAtSameMomentAs(t),
        };
      });
      if (r.method == 'PATCH' && hit) {
        final v = jsonDecode(r.body) as Map<String, dynamic>;
        row = {...row, 'title': v['title'] as String, 'updated_at': v['updated_at'] as String};
        if (loseReply) throw http.ClientException('reply lost');
      } else if (r.method != 'PATCH' && !r.url.queryParameters.containsKey('id')) {
        return offline(r); // the re-pull never gets through
      }
      return http.Response(hit ? '[{"id":"s"}]' : '[]', 200, request: r);
    }

    test('two offline edits both go through', () async {
      songs = offline;
      await sync.updateSong(id: 's', title: 'First');
      await sync.updateSong(id: 's', title: 'Second');
      final before = sync.rejectedCount.value;
      songs = server;
      await sync.syncAll();
      expect(row['title'], 'Second');
      expect(sync.rejectedCount.value, before);
    });

    test("two offline edits don't undo a teammate's", () async {
      songs = offline;
      await sync.updateSong(id: 's', title: 'First');
      await sync.updateSong(id: 's', title: 'Second');
      row = {...row, 'title': 'Teammate', 'updated_at': '2026-06-01T09:00:00Z'};
      songs = server;
      await sync.syncAll();
      expect(row['title'], 'Teammate');
      expect(sync.pendingCount.value, 0);

      // What they typed is offered back, to them only, until a save goes through.
      expect((await sync.refusedSongEdit('s'))!['title'], 'Second');
      await signIn('b');
      expect(await sync.refusedSongEdit('s'), isNull);
      songs = (r) => http.Response('[{"id":"s"}]', 200, request: r);
      expect(await sync.updateSong(id: 's', title: 'By B'), isTrue);
      songs = server;
      await signIn('a');
      expect((await sync.refusedSongEdit('s'))!['title'], 'Second');
      await db.replaceAll(db.songs, [
        SongsCompanion.insert(id: 's', title: 'Teammate', updatedAt: DateTime.utc(2026, 6, 1, 9)),
      ]);
      expect(await sync.updateSong(id: 's', title: 'Second'), isTrue);
      expect(row['title'], 'Second');
      expect(await sync.refusedSongEdit('s'), isNull);
    });

    test('an edit begun before a teammate saved is held back, online or later', () async {
      final opened = DateTime.utc(2026, 5, 1, 9);
      final theirs = DateTime.utc(2026, 6, 1, 9);
      row = {...row, 'title': 'Teammate', 'updated_at': theirs.toIso8601String()};
      await db.replaceAll(db.songs, [
        SongsCompanion.insert(id: 's', title: 'Teammate', updatedAt: theirs), // synced meanwhile
      ]);
      songs = server;
      expect(await sync.updateSong(id: 's', title: 'Mine', editedFrom: opened), isFalse);
      songs = offline;
      expect(await sync.updateSong(id: 's', title: 'Mine', editedFrom: opened), isFalse);
      songs = server;
      expect(row['title'], 'Teammate');
      // Told about it, they choose to replace it.
      expect(await sync.updateSong(id: 's', title: 'Mine', editedFrom: theirs), isTrue);
      expect(row['title'], 'Mine');
    });

    test('a setlist song or import is safe to send again', () async {
      final prefer = <String?>[];
      reply = (r) {
        prefer.add(r.headers['prefer']);
        return http.Response('', 201, request: r);
      };
      songs = (r) => r.method == 'POST' ? reply(r) : offline(r); // the re-pull
      expect(await sync.addSongToSetlist('l', 's'), isTrue);
      final row = {'id': SyncService.newId(), 'title': 'A'};
      final done = await sync.bulkInsertSongs([row], skipExisting: false);
      expect(done, (added: 1, skipped: 0));
      expect(prefer, everyElement(contains('ignore-duplicates')));
      expect(prefer, hasLength(2));
    });

    test('adding a song again after a lost reply makes one song', () async {
      final posted = <String?, String>{};
      var answers = false;
      songs = (r) {
        if (r.method != 'POST') return offline(r); // the re-pull
        final v = jsonDecode(r.body) as Map<String, dynamic>;
        posted[v['id'] as String?] = v['title'] as String;
        return answers ? http.Response('', 201, request: r) : offline(r);
      };
      final form = SyncService.newId();
      expect(await sync.createSong(formId: form, title: 'New'), isNull);
      answers = true;
      expect(await sync.createSong(formId: form, title: 'New'), posted.keys.single);
      await sync.createSong(formId: form, title: 'Another');
      expect(posted.values, ['New', 'Another'], reason: 'replaces nothing');
    });

    test('an offline edit after a save whose re-pull failed is kept', () async {
      songs = server;
      await sync.updateSong(id: 's', title: 'Online');
      expect((await db.watchSong('s').first)!.title, 'Online');
      songs = offline;
      await sync.updateSong(id: 's', title: 'Offline');
      songs = server;
      await sync.syncAll();
      expect(row['title'], 'Offline');
    });

    test('an edit whose reply was lost is not reported as unsaved', () async {
      final before = sync.rejectedCount.value;
      songs = server;
      loseReply = true;
      await sync.updateSong(id: 's', title: 'Saved');
      expect(sync.pendingCount.value, 1);
      loseReply = false;
      await sync.syncAll();
      expect(sync.pendingCount.value, 0);
      expect(row['title'], 'Saved');
      expect(sync.rejectedCount.value, before);
    });
  });
}
