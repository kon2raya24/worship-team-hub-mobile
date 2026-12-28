import 'package:flutter_test/flutter_test.dart';
import 'package:worship_team_hub/data/db/app_db.dart';
import 'package:worship_team_hub/features/schedule/roster.dart';

final day = DateTime(2027, 1, 10);
UpcomingAssignment a(String who, String role, [String status = 'pending', DateTime? on]) =>
    UpcomingAssignment(
      assignment: ScheduleAssignmentRow(
          id: '$who-$role', serviceDate: on ?? day, userId: who, role: role, status: status),
      memberName: who,
    );
ProfileRow p(String id, [String plays = '']) =>
    ProfileRow(id: id, displayName: id, role: 'member', instrumentsCsv: plays);

void main() {
  test("a role is open until someone who hasn't said no has it", () {
    expect(openRoles([a('ana', 'Keys')]), isNot(contains('Keys')));
    expect(openRoles([a('ana', 'Keys', 'declined')]), contains('Keys'));
    expect(openRoles([a('ana', 'Keys', 'declined'), a('ben', 'Keys', 'accepted')]),
        isNot(contains('Keys')));
  });

  test('band order, unknown roles last', () {
    expect([for (final r in sortRoster([a('x', 'Usher'), a('y', 'Drums'), a('z', 'Worship Leader')])) r.assignment.role],
        ['Worship Leader', 'Drums', 'Usher']);
  });

  test('a day stays open until every role on it is answered', () {
    expect(dayStatus([a('x', 'Keys', 'accepted'), a('x', 'Drums')]), 'pending');
    expect(dayStatus([a('x', 'Keys', 'accepted'), a('x', 'Drums', 'declined')]), 'declined');
    expect(dayStatus([a('x', 'Keys', 'accepted')]), 'accepted');
    expect(unansweredDays([a('x', 'Keys'), a('x', 'Drums'), a('y', 'Keys', 'pending', DateTime(2027, 2))], 'x'), 1);
  });

  test('free and fitting first, away last, never twice in one role', () {
    final list = candidates('Keys', day, [p('away', 'keys'), p('drummer', 'drums'), p('pianist', 'piano'), p('busy', 'keys'), p('has it')],
        [a('has it', 'Keys'), a('busy', 'Drums')], [const AwayRow(userId: 'away', day: '2027-01-10')]);
    expect([for (final c in list) c.member.id], ['pianist', 'busy', 'drummer', 'away']);
    expect(list[1].also, ['Drums']);
  });

  test('leaders hear about refusals, clashes and gaps for four weeks, not beyond', () {
    final t = startOfToday();
    DateTime on(int days) => DateTime(t.year, t.month, t.day + days);
    final todo = needsAttention(
      [on(3), on(10)],
      [SetlistRow(id: 's', serviceDate: on(3))],
      [a('ana', 'Keys', 'declined', on(3)), a('ben', 'Drums', 'accepted', on(3)), a('cy', 'Keys', 'declined', on(40))],
      [AwayRow(userId: 'ben', day: ymd(on(3))), AwayRow(userId: 'ana', day: ymd(on(3)))],
    );
    expect([for (final x in todo) x.text],
        ['ana can’t do Keys', 'ben is away but down for Drums', 'No team yet', 'No setlist yet']);
    expect((todo.last.day, todo.last.plan), (on(10), true));
  });
}
