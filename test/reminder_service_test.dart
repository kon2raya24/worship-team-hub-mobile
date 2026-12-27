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
      if (call.method.startsWith('cancelAll')) pending.clear();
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
          ),
        );
    final stale = ReminderService.sync([on(7), on(14)], 'u');
    await Future.wait([stale, ReminderService.sync([on(7)], 'u')]);
    expect(pending, hasLength(1));
  });
}
