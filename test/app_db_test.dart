import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:worship_team_hub/data/db/app_db.dart';

SongsCompanion _song(String id, String title) => SongsCompanion.insert(
      id: id,
      title: title,
      updatedAt: DateTime(2026),
    );

void main() {
  late AppDb db;
  setUp(() => db = AppDb.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('replaceAll drops rows the server no longer has', () async {
    await db.replaceAll(db.songs, [_song('a', 'A'), _song('b', 'B')]);
    await db.replaceAll(db.songs, [_song('b', 'B')]);
    expect((await db.watchAllSongs().first).map((s) => s.id), ['b']);
    await db.replaceAll(db.songs, <SongsCompanion>[]);
    expect(await db.watchAllSongs().first, isEmpty);
  });

  test('watchSetlistSongs joins songs in position order and stays live', () async {
    await db.replaceAll(db.songs, [_song('a', 'Alpha'), _song('b', 'Beta')]);
    SetlistSongsCompanion join(String song, int pos) =>
        SetlistSongsCompanion.insert(setlistId: 's1', songId: song, position: pos);
    await db.replaceSetlistSongs('s1', [join('a', 2), join('b', 1)]);

    final stream = db.watchSetlistSongs('s1');
    expect((await stream.first).map((r) => r.$2.title), ['Beta', 'Alpha']);

    await db.replaceSetlistSongs('s1', [join('a', 1)]);
    expect((await stream.first).map((r) => r.$2.title), ['Alpha']);
  });

  test('ymd and startOfToday', () {
    expect(ymd(DateTime(2026, 3, 7, 23, 59)), '2026-03-07');
    final t = startOfToday();
    expect([t.hour, t.minute, t.second], [0, 0, 0]);
  });

  test('a phone with the last version keeps its data and gains answers', () async {
    final old = AppDb.forTesting(NativeDatabase.memory(setup: (raw) {
      raw.execute("CREATE TABLE profiles (id TEXT NOT NULL PRIMARY KEY, display_name TEXT NOT NULL, role TEXT NOT NULL DEFAULT 'member')");
      raw.execute('CREATE TABLE schedule_assignments (id TEXT NOT NULL PRIMARY KEY, service_date INTEGER NOT NULL, user_id TEXT NOT NULL, role TEXT NOT NULL)');
      raw.execute("INSERT INTO profiles VALUES ('u', 'Ana', 'leader')");
      raw.execute("INSERT INTO schedule_assignments VALUES ('a', 4070908800, 'u', 'Keys')");
      raw.execute('PRAGMA user_version = 4');
    }));
    addTearDown(old.close);
    final row = (await old.watchUpcomingAssignments().first).single;
    expect((row.memberName, row.assignment.role, row.assignment.status), ('Ana', 'Keys', 'pending'));
    await old.into(old.unavailableDates).insert(UnavailableDatesCompanion.insert(userId: 'u', day: '2099-01-04'));
    await old.update(old.profiles).write(const ProfilesCompanion(instrumentsCsv: Value('Keys')));
    expect((await old.watchAway().first).single.day, '2099-01-04');
  });
}
