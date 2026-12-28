import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:worship_team_hub/core/reminder_service.dart';
import 'package:worship_team_hub/data/db/app_db.dart';

void main() {
  test('overlapping rebuilds leave only the latest schedule', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    final pending = <int>{};
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('dexterous.com/flutter/local_notifications'),
            (call) async {
      await Future<void>.delayed(const Duration(milliseconds: 2));
      if (call.method == 'pendingNotificationRequests') {
        return [for (final id in pending) {'id': id}];
      }
      if (call.method == 'cancel') pending.remove((call.arguments as Map)['id']);
      if (call.method == 'zonedSchedule') {
        pending.add((call.arguments as Map)['id'] as int);
      }
      return true;
    });
    final now = DateTime.now();
    UpcomingAssignment on(int days) => UpcomingAssignment(
          memberName: 'M',
          assignment: ScheduleAssignmentRow(
            id: '$days',
            serviceDate: DateTime(now.year, now.month, now.day + days),
            userId: 'u',
            role: 'Keys',
            status: 'pending',
          ),
        );
    final stale = ReminderService.sync([on(7), on(14)], 'u');
    await Future.wait([stale, ReminderService.sync([on(7)], 'u')]);
    expect(pending, hasLength(1));

    // Due but not shown yet (Android can be minutes late): a sync in between
    // must leave it alone.
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final late = tomorrow.year * 10000 + tomorrow.month * 100 + tomorrow.day;
    pending.add(late);
    await ReminderService.sync([on(1), on(7)], 'u');
    expect(pending, contains(late));
    await ReminderService.sync([on(7)], 'u');
    expect(pending, isNot(contains(late)));
  });
}
