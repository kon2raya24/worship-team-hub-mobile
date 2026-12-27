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

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await Supabase.initialize(
      url: 'http://localhost:1',
      publishableKey: 'k',
      debug: false,
      httpClient: MockClient((r) async {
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
    expect(sync.pendingCount.value, 7);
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
      'POST schedule_assignments',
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

  test("a queued song edit can't undo a later one", () async {
    await db.replaceAll(db.songs, [
      SongsCompanion.insert(id: 's', title: 'S', updatedAt: DateTime.utc(2026, 5, 1, 9)),
    ]);
    final checks = <String?>[];
    reply = (r) => throw http.ClientException('offline');
    await sync.updateSong(id: 's', title: 'First');
    await sync.updateSong(id: 's', title: 'Second');
    reply = (r) {
      checks.add(r.url.queryParameters['updated_at']);
      return http.Response('[{"id":"s"}]', 200, request: r);
    };
    await sync.syncAll();
    expect(checks.first, 'lt.2026-05-01T09:00:01.000Z');
    // The second edit builds on the first, so it expects the first's time.
    expect(DateTime.parse(checks[1]!.substring(3)).isAfter(DateTime(2026, 12)), isTrue);
  });
}
