import 'package:flutter_test/flutter_test.dart';
import 'package:worship_team_hub/features/schedule/ui/schedule_screen.dart';

void main() {
  test('nextFourSundays includes today when today is Sunday', () {
    expect(nextFourSundays(DateTime(2026, 12, 27, 9)).first, DateTime(2026, 12, 27));
    expect(nextFourSundays(DateTime(2026, 12, 28)).first, DateTime(2027, 1, 3));
  });

  test('custom-date services show up in order, without duplicating Sundays', () {
    final sundays = nextFourSundays(DateTime(2026, 12, 28));
    final midweek = DateTime(2026, 12, 31);
    final farOut = DateTime(2027, 4, 2);
    expect(
      scheduleDates(sundays, [farOut, sundays[1], midweek]),
      [midweek, ...sundays, farOut],
    );
  });
}
