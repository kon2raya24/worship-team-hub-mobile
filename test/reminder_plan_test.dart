import 'package:flutter_test/flutter_test.dart';
import 'package:worship_team_hub/core/reminder_service.dart';
import 'package:worship_team_hub/data/db/app_db.dart';

UpcomingAssignment _a(String user, DateTime date, String role, [String status = 'pending']) => UpcomingAssignment(
      assignment: ScheduleAssignmentRow(id: '$user$date$role', serviceDate: date, userId: user, role: role, status: status),
      memberName: user,
    );

void main() {
  test('one reminder per service date, evening before, mine only, future only', () {
    final sun1 = DateTime(2026, 11, 1);
    final sun2 = DateTime(2026, 11, 8);
    final plan = reminderPlan([
      _a('me', sun1, 'Vocals'),
      _a('me', sun1, 'Keys'),
      _a('other', sun1, 'Drums'),
      _a('me', sun2, 'Guitar'),
    ], 'me', DateTime(2026, 10, 31, 12));

    expect(plan.length, 2);
    expect(plan.first.at, DateTime(2026, 10, 31, 18));
    expect(plan.first.body, 'Vocals, Keys');
    expect(plan.first.id, 20261101);

    expect(reminderPlan([_a('me', sun1, 'Vocals', 'declined'), _a('me', sun1, 'Keys', 'accepted')], 'me',
        DateTime(2026, 10, 31, 12)).single.body, 'Keys', reason: 'they said no to the other');

    // After 18:00 the evening before, that reminder is no longer scheduled.
    expect(reminderPlan([_a('me', sun1, 'Vocals')], 'me', DateTime(2026, 10, 31, 19)), isEmpty);
  });

  test('month boundary: service on the 1st reminds on the last day of the previous month', () {
    final plan = reminderPlan([_a('me', DateTime(2026, 3, 1), 'Bass')], 'me', DateTime(2026, 2, 1));
    expect(plan.single.at, DateTime(2026, 2, 28, 18));
  });
}
