import 'package:flutter_test/flutter_test.dart';
import 'package:heartsafe_inr/logic/dose_parse.dart';
import 'package:heartsafe_inr/logic/dose_status.dart';
import 'package:heartsafe_inr/logic/ttr.dart';

void main() {
  group('rosendaalTtr', () {
    final d0 = DateTime(2026, 1, 1);
    InrPoint p(int day, double v) =>
        (at: d0.add(Duration(days: day)), value: v);

    test('needs at least 2 readings', () {
      expect(rosendaalTtr([], 2, 3), isNull);
      expect(rosendaalTtr([p(0, 2.5)], 2, 3), isNull);
    });

    test('all in range is 100%', () {
      expect(rosendaalTtr([p(0, 2.2), p(10, 2.8)], 2, 3), 1.0);
    });

    test('flat line outside range is 0%', () {
      expect(rosendaalTtr([p(0, 1.5), p(10, 1.5)], 2, 3), 0.0);
    });

    // Hand calculation: 1.5 -> 3.5 over 10 days crosses 2.0 at day 2.5 and
    // 3.0 at day 7.5, so 5 of 10 days are in range = 50%.
    test('linear crossing matches hand calculation', () {
      expect(rosendaalTtr([p(0, 1.5), p(10, 3.5)], 2, 3), closeTo(0.5, 1e-9));
    });

    // Segment 1 (10 days): 2.5 -> 2.5, all in range = 10 days.
    // Segment 2 (20 days): 2.5 -> 4.5, in range until 3.0 = 1/4 = 5 days.
    // TTR = 15 / 30 = 50%.
    test('weights segments by duration, order independent', () {
      final r = rosendaalTtr([p(30, 4.5), p(0, 2.5), p(10, 2.5)], 2, 3);
      expect(r, closeTo(0.5, 1e-9));
    });

    test('readings at the same moment add no time', () {
      expect(rosendaalTtr([p(0, 2.5), p(0, 5.0)], 2, 3), isNull);
    });
  });

  group('doseState', () {
    final now = DateTime(2026, 12, 18, 20, 0);

    test('parses HH:mm', () {
      expect(scheduledToday('18:30', now), DateTime(2026, 12, 18, 18, 30));
      expect(scheduledToday('25:00', now), isNull);
      expect(scheduledToday('abc', now), isNull);
    });

    test('taken wins', () {
      expect(
        doseState(
          takenToday: true,
          scheduled: now.subtract(const Duration(hours: 9)),
          now: now,
        ),
        DoseState.taken,
      );
    });

    test('due before time, overdue within 4h, missed after', () {
      DoseState at(Duration ago) =>
          doseState(takenToday: false, scheduled: now.subtract(ago), now: now);
      expect(at(const Duration(minutes: -30)), DoseState.due);
      expect(at(const Duration(hours: 1)), DoseState.overdue);
      expect(at(const Duration(hours: 4)), DoseState.missed);
    });

    test('no scheduled time is just due', () {
      expect(
        doseState(takenToday: false, scheduled: null, now: now),
        DoseState.due,
      );
    });
  });

  group('parseDose', () {
    test('accepts quarter-mg steps from 0.25 to 20', () {
      expect(parseDose('7.5'), 7.5);
      expect(parseDose('1,25'), 1.25);
      expect(parseDose(' 2 '), 2.0);
      expect(parseDose('0.25'), 0.25);
      expect(parseDose('20'), 20.0);
    });

    test('rejects empty, out of range and odd steps', () {
      expect(parseDose(''), isNull);
      expect(parseDose('.'), isNull);
      expect(parseDose('0'), isNull);
      expect(parseDose('20.25'), isNull);
      expect(parseDose('2.3'), isNull);
    });
  });
}
