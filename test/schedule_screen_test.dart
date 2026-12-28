import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:worship_team_hub/core/theme.dart';
import 'package:worship_team_hub/data/db/app_db.dart';
import 'package:worship_team_hub/data/sync/sync_service.dart';
import 'package:worship_team_hub/features/auth/auth_provider.dart';
import 'package:worship_team_hub/features/schedule/ui/schedule_screen.dart';

void main() {
  testWidgets('leaders see gaps, answers and who is away; members see neither gaps nor remove',
      (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    tester.view.physicalSize = const Size(800, 6000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final db = AppDb.forTesting(NativeDatabase.memory());
    final sunday = nextFourSundays(DateTime.now()).first;
    await tester.runAsync(() async {
      await db.replaceAll(db.profiles, [
        ProfilesCompanion.insert(id: 'me', displayName: 'Ana Cruz', role: const Value('leader')),
        ProfilesCompanion.insert(id: 'ben', displayName: 'Ben Reyes'),
      ]);
      await db.replaceAll(db.scheduleAssignments, [
        ScheduleAssignmentsCompanion.insert(id: '1', serviceDate: sunday, userId: 'me', role: 'Keys'),
        ScheduleAssignmentsCompanion.insert(id: '2', serviceDate: sunday, userId: 'ben', role: 'Drums'),
      ]);
      await db.replaceAll(db.unavailableDates,
          [UnavailableDatesCompanion.insert(userId: 'ben', day: ymd(sunday))]);
    });
    Future<void> show({required bool leader}) async {
      final me = ProfileRow(
          id: 'me', displayName: 'Ana Cruz', role: leader ? 'leader' : 'member', instrumentsCsv: '');
      await tester.pumpWidget(ProviderScope(
        key: ValueKey(leader),
        overrides: [
          appDbProvider.overrideWithValue(db),
          currentProfileProvider.overrideWith((ref) => Stream.value(me)),
        ],
        child: MaterialApp(theme: Sanctuary.buildTheme(Brightness.light), home: const ScheduleScreen()),
      ));
      for (var i = 0; i < 8; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
        await tester.pump(const Duration(milliseconds: 50));
        tester.takeException(); // the fonts aren't there in tests
      }
    }

    await show(leader: true);
    final leaderSees = [
      find.text('You’re on Keys').evaluate().length,
      find.text('I can serve').evaluate().length,
      find.text('Marked this day as away').evaluate().length,
      find.text('Still open').evaluate().length,
      find.byTooltip('Remove Ben Reyes from Drums').evaluate().length,
      find.textContaining('0 of 2 confirmed').evaluate().length,
    ];
    await show(leader: false);
    final memberSees = [
      find.text('I can serve').evaluate().length,
      find.text('Still open').evaluate().length,
      find.byTooltip('Remove Ben Reyes from Drums').evaluate().length,
      find.byTooltip('Add someone').evaluate().length,
    ];
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
    tester.takeException();
    expect(leaderSees, [1, 1, 1, 1, 1, 1]);
    expect(memberSees, [1, 0, 0, 0]);
  });
}
