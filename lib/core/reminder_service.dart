import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../data/db/app_db.dart';

/// One "you're serving tomorrow" notification.
typedef Reminder = ({int id, DateTime at, String body});

int _idFor(DateTime serviceDate) =>
    serviceDate.year * 10000 + serviceDate.month * 100 + serviceDate.day;

/// Reminders for [userId]'s upcoming services: one per service date, at
/// 18:00 local the evening before, listing every role they hold that day.
/// Past reminder times are skipped.
List<Reminder> reminderPlan(
  List<UpcomingAssignment> assignments,
  String userId,
  DateTime now,
) {
  final rolesByDate = <DateTime, List<String>>{};
  for (final a in assignments) {
    if (a.assignment.userId != userId || a.assignment.status == 'declined') continue;
    rolesByDate.putIfAbsent(a.assignment.serviceDate, () => []).add(a.assignment.role);
  }
  return [
    for (final MapEntry(key: d, value: roles) in rolesByDate.entries)
      if (DateTime(d.year, d.month, d.day - 1, 18) case final at when at.isAfter(now))
        (id: _idFor(d), at: at, body: roles.join(', ')),
  ];
}

/// Local schedule reminders. Rebuilt from the synced schedule whenever it
/// changes, so adds / removals on the web are picked up on the next sync.
class ReminderService {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _ready = false;
  static Future<void> _last = Future.value();

  /// One rebuild at a time: a sync emits the old schedule and then the new one,
  /// and overlapping rebuilds could leave a removed service's reminder behind.
  static Future<void> _serial(Future<void> Function() op) =>
      _last = _last.then((_) => op());

  static Future<void> _init() async {
    if (_ready) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@drawable/ic_stat_notify'),
      ),
    );
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    _ready = true;
  }

  /// Makes the pending reminders match [reminderPlan] for [userId].
  static Future<void> sync(List<UpcomingAssignment> assignments, String userId) =>
      _serial(() => _sync(assignments, userId));

  static Future<void> _sync(List<UpcomingAssignment> assignments, String userId) async {
    try {
      await _init();
      // Only cancel dates [userId] no longer serves on. Android may show a
      // reminder some minutes late, and by then it has left the plan.
      final serving = {
        for (final a in assignments)
          if (a.assignment.userId == userId && a.assignment.status != 'declined')
            _idFor(a.assignment.serviceDate),
      };
      for (final p in await _plugin.pendingNotificationRequests()) {
        if (!serving.contains(p.id)) await _plugin.cancel(id: p.id);
      }
      for (final r in reminderPlan(assignments, userId, DateTime.now())) {
        await _plugin.zonedSchedule(
          id: r.id,
          title: "You're serving tomorrow",
          body: r.body,
          // An absolute instant — the local wall time was resolved above, so
          // no timezone database is needed.
          scheduledDate: tz.TZDateTime.from(r.at, tz.UTC),
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              'schedule_reminders',
              'Schedule reminders',
              channelDescription: "The evening before a service you're on",
            ),
          ),
          // Inexact: no exact-alarm permission needed; a few minutes' drift
          // is fine for an evening-before reminder.
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    } catch (e, st) {
      if (kDebugMode) debugPrint('Schedule reminders failed: $e\n$st');
    }
  }

  /// On sign-out — the next user must not get this user's reminders.
  static Future<void> clear() => _serial(() async {
        try {
          await _init();
          await _plugin.cancelAllPendingNotifications();
        } catch (_) {}
      });
}
