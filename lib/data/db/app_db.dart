import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_db.g.dart';

/// Mirrors `public.songs` from the web Supabase schema.
/// All IDs are UUID strings from Postgres.
@DataClassName('SongRow')
class Songs extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get artist => text().nullable()();
  TextColumn get originalKey => text().nullable()();
  IntColumn get bpm => integer().nullable()();
  TextColumn get tagsCsv => text().withDefault(const Constant(''))();
  TextColumn get chordproBody => text().withDefault(const Constant(''))();
  TextColumn get referenceUrl => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Mirrors `public.setlists`.
@DataClassName('SetlistRow')
class Setlists extends Table {
  TextColumn get id => text()();
  DateTimeColumn get serviceDate => dateTime()();
  TextColumn get theme => text().nullable()();
  TextColumn get notes => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Mirrors `public.setlist_songs` (join table).
@DataClassName('SetlistSongRow')
class SetlistSongs extends Table {
  TextColumn get setlistId => text()();
  TextColumn get songId => text()();
  TextColumn get playedInKey => text().nullable()();
  IntColumn get position => integer()();

  @override
  Set<Column> get primaryKey => {setlistId, songId};
}

/// Mirrors `public.profiles` — just the bits we need offline (name + role).
@DataClassName('ProfileRow')
class Profiles extends Table {
  TextColumn get id => text()();
  TextColumn get displayName => text()();
  TextColumn get role => text().withDefault(const Constant('member'))();
  TextColumn get instrumentsCsv => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Mirrors `public.schedule_assignments`.
@DataClassName('ScheduleAssignmentRow')
class ScheduleAssignments extends Table {
  TextColumn get id => text()();
  DateTimeColumn get serviceDate => dateTime()();
  TextColumn get userId => text()();
  TextColumn get role => text()();

  /// pending | accepted | declined
  TextColumn get status => text().withDefault(const Constant('pending'))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Mirrors `public.unavailable_dates`: days someone can't serve.
@DataClassName('AwayRow')
class UnavailableDates extends Table {
  TextColumn get userId => text()();

  /// `yyyy-MM-dd`, as the server sends it.
  TextColumn get day => text()();

  @override
  Set<Column> get primaryKey => {userId, day};
}

@DataClassName('DevotionRow')
class Devotions extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get body => text()();
  TextColumn get scriptureRef => text().nullable()();
  DateTimeColumn get publishedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PrayerRequestRow')
class PrayerRequests extends Table {
  TextColumn get id => text()();
  TextColumn get authorId => text().nullable()();
  TextColumn get authorName => text().nullable()();
  TextColumn get body => text()();
  BoolColumn get isAnswered => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('AnnouncementRow')
class Announcements extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get body => text()();
  BoolColumn get pinned => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Mirrors `public.song_notes`.
@DataClassName('SongNoteRow')
class SongNotes extends Table {
  TextColumn get id => text()();
  TextColumn get songId => text()();
  TextColumn get authorId => text().nullable()();
  TextColumn get authorName => text().nullable()();
  TextColumn get body => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(
  tables: [
    Songs,
    Setlists,
    SetlistSongs,
    Profiles,
    ScheduleAssignments,
    UnavailableDates,
    Devotions,
    PrayerRequests,
    Announcements,
    SongNotes,
  ],
)
class AppDb extends _$AppDb {
  AppDb() : super(_openConnection());

  /// In-memory database for tests.
  AppDb.forTesting(super.e);

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(profiles);
            await m.createTable(scheduleAssignments);
          }
          if (from < 3) {
            await m.createTable(devotions);
            await m.createTable(prayerRequests);
            await m.createTable(announcements);
          }
          if (from < 4) {
            await m.createTable(songNotes);
          }
          if (from < 5) {
            await m.createTable(unavailableDates);
            // Tables made above already have these columns.
            if (from >= 2) {
              await m.addColumn(profiles, profiles.instrumentsCsv);
              await m.addColumn(scheduleAssignments, scheduleAssignments.status);
            }
          }
        },
      );

  // ── Songs ────────────────────────────────────────────────────────────
  Stream<List<SongRow>> watchAllSongs() =>
      (select(songs)..orderBy([(t) => OrderingTerm.asc(t.title)])).watch();

  /// Reactive single-song lookup — re-emits whenever the row changes (e.g.
  /// after an edit syncs), so the detail view stays in sync with the list.
  Stream<SongRow?> watchSong(String id) =>
      (select(songs)..where((t) => t.id.equals(id))).watchSingleOrNull();

  // ── Full-table cache refresh ─────────────────────────────────────────
  /// Replace, not upsert, so rows deleted on the server are removed locally.
  /// Each sync pulls the full (windowed) set, so the pulled set is
  /// authoritative.
  Future<void> replaceAll<T extends Table, D>(
    TableInfo<T, D> table,
    List<Insertable<D>> rows,
  ) =>
      transaction(() async {
        await delete(table).go();
        if (rows.isNotEmpty) await batch((b) => b.insertAll(table, rows));
      });

  // ── Setlists ─────────────────────────────────────────────────────────
  Stream<List<SetlistRow>> watchUpcomingSetlists() {
    final startOfDay = startOfToday();
    return (select(setlists)
          ..where((t) => t.serviceDate.isBiggerOrEqualValue(startOfDay))
          ..orderBy([(t) => OrderingTerm.asc(t.serviceDate), (t) => OrderingTerm.asc(t.theme)]))
        .watch();
  }

  /// Reactive single-setlist lookup — works for past or upcoming setlists, so
  /// the detail screen can open any setlist, not only upcoming ones.
  Stream<SetlistRow?> watchSetlist(String id) =>
      (select(setlists)..where((t) => t.id.equals(id))).watchSingleOrNull();

  /// Past setlists (before today), newest first.
  Stream<List<SetlistRow>> watchPastSetlists() {
    final startOfDay = startOfToday();
    return (select(setlists)
          ..where((t) => t.serviceDate.isSmallerThanValue(startOfDay))
          ..orderBy([(t) => OrderingTerm.desc(t.serviceDate), (t) => OrderingTerm.asc(t.theme)]))
        .watch();
  }

  // ── Setlist songs ────────────────────────────────────────────────────
  Future<List<SetlistSongRow>> getSetlistSongs(String setlistId) {
    return (select(setlistSongs)
          ..where((t) => t.setlistId.equals(setlistId))
          ..orderBy([(t) => OrderingTerm.asc(t.position)]))
        .get();
  }

  /// A setlist's songs joined to song metadata, ordered by position. Live, so
  /// adds / removes / reorders show as soon as the re-pull lands.
  Stream<List<(SetlistSongRow, SongRow)>> watchSetlistSongs(String setlistId) {
    final query = select(setlistSongs).join([
      innerJoin(songs, songs.id.equalsExp(setlistSongs.songId)),
    ])
      ..where(setlistSongs.setlistId.equals(setlistId))
      ..orderBy([OrderingTerm.asc(setlistSongs.position)]);
    return query.watch().map((rows) => [
          for (final r in rows) (r.readTable(setlistSongs), r.readTable(songs)),
        ]);
  }

  /// Replace-all semantics: we wipe rows for this setlist then insert the
  /// fresh server snapshot. Cheaper than diffing and idempotent.
  Future<void> replaceSetlistSongs(
    String setlistId,
    List<SetlistSongsCompanion> rows,
  ) async {
    await transaction(() async {
      await (delete(setlistSongs)..where((t) => t.setlistId.equals(setlistId)))
          .go();
      if (rows.isEmpty) return;
      await batch((b) {
        b.insertAll(setlistSongs, rows);
      });
    });
  }

  // ── Profiles ─────────────────────────────────────────────────────────
  Stream<ProfileRow?> watchProfile(String id) =>
      (select(profiles)..where((t) => t.id.equals(id))).watchSingleOrNull();

  Stream<List<ProfileRow>> watchAllProfiles() =>
      (select(profiles)..orderBy([(t) => OrderingTerm.asc(t.displayName)]))
          .watch();

  // ── Song notes ───────────────────────────────────────────────────────
  Stream<List<SongNoteRow>> watchSongNotes(String songId) =>
      (select(songNotes)
            ..where((t) => t.songId.equals(songId))
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
          .watch();

  Future<void> replaceSongNotes(
    String songId,
    List<SongNotesCompanion> rows,
  ) async {
    await transaction(() async {
      await (delete(songNotes)..where((t) => t.songId.equals(songId))).go();
      if (rows.isEmpty) return;
      await batch((b) => b.insertAll(songNotes, rows));
    });
  }

  // ── Schedule assignments ─────────────────────────────────────────────
  /// Watches upcoming assignments joined to member display name.
  Stream<List<UpcomingAssignment>> watchUpcomingAssignments() {
    final startOfDay = startOfToday();
    final query = (select(scheduleAssignments).join([
      leftOuterJoin(
        profiles,
        profiles.id.equalsExp(scheduleAssignments.userId),
      ),
    ])
      ..where(scheduleAssignments.serviceDate.isBiggerOrEqualValue(startOfDay))
      ..orderBy([
        OrderingTerm.asc(scheduleAssignments.serviceDate),
        OrderingTerm.asc(scheduleAssignments.role),
      ]));
    return query.watch().map((rows) {
      return rows.map((row) {
        final a = row.readTable(scheduleAssignments);
        final p = row.readTableOrNull(profiles);
        return UpcomingAssignment(
          assignment: a,
          memberName: p?.displayName ?? 'Member',
        );
      }).toList();
    });
  }

  Future<void> replaceUpcomingAssignments(
    List<ScheduleAssignmentsCompanion> rows,
  ) async {
    final startOfDay = startOfToday();
    await transaction(() async {
      await (delete(scheduleAssignments)
            ..where((t) => t.serviceDate.isBiggerOrEqualValue(startOfDay)))
          .go();
      if (rows.isEmpty) return;
      await batch((b) {
        b.insertAll(scheduleAssignments, rows);
      });
    });
  }

  Stream<List<AwayRow>> watchAway() => (select(unavailableDates)
        ..where((t) => t.day.isBiggerOrEqualValue(ymd(startOfToday())))
        ..orderBy([(t) => OrderingTerm.asc(t.day)]))
      .watch();

  Stream<List<DevotionRow>> watchDevotions() =>
      (select(devotions)..orderBy([(t) => OrderingTerm.desc(t.publishedAt)]))
          .watch();

  /// Reactive single-devotion lookup — re-emits when the row changes, so the
  /// detail view stays fresh (mirrors [AppDb.watchSong]).
  Stream<DevotionRow?> watchDevotion(String id) =>
      (select(devotions)..where((t) => t.id.equals(id))).watchSingleOrNull();

  Stream<List<PrayerRequestRow>> watchPrayerRequests() =>
      (select(prayerRequests)
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
          .watch();

  Stream<List<AnnouncementRow>> watchAnnouncements() =>
      (select(announcements)
            ..orderBy([
              (t) => OrderingTerm.desc(t.pinned),
              (t) => OrderingTerm.desc(t.createdAt),
            ]))
          .watch();
}

class UpcomingAssignment {
  UpcomingAssignment({required this.assignment, required this.memberName});
  final ScheduleAssignmentRow assignment;
  final String memberName;
}

/// Local midnight today.
DateTime startOfToday() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

/// `yyyy-MM-dd`, the format of Supabase `date` columns.
String ymd(DateTime d) => d.toIso8601String().substring(0, 10);

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'worship_team_hub.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
