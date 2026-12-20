import 'package:flutter_test/flutter_test.dart';
import 'package:heartsafe_inr/logic/reminder_plan.dart';

void main() {
  group('planReminders', () {
    List<PlannedReminder> plan(
      DateTime now, {
      bool taken = false,
      bool followUp = true,
      String at = '18:00',
    }) => planReminders(
      hhmm: at,
      now: now,
      takenToday: taken,
      followUp: followUp,
    );

    test('before the dose time: today and the next days, with follow-ups', () {
      final p = plan(DateTime(2026, 12, 20, 9));
      expect(p.length, reminderDays * 2);
      expect(p[0].at, DateTime(2026, 12, 20, 18));
      expect(p[0].kind, ReminderKind.dose);
      expect(p[1].at, DateTime(2026, 12, 20, 19));
      expect(p[1].kind, ReminderKind.followUp);
      expect(p[2].at, DateTime(2026, 12, 21, 18));
    });

    test('taken today: starts tomorrow', () {
      final p = plan(DateTime(2026, 12, 20, 9), taken: true);
      expect(p.length, (reminderDays - 1) * 2);
      expect(p.first.at, DateTime(2026, 12, 21, 18));
    });

    test('within the hour after the dose time: only the follow-up today', () {
      final p = plan(DateTime(2026, 12, 20, 18, 30));
      expect(p.first.at, DateTime(2026, 12, 20, 19));
      expect(p.first.kind, ReminderKind.followUp);
      expect(p[1].at, DateTime(2026, 12, 21, 18));
    });

    test('later in the day: starts tomorrow', () {
      final p = plan(DateTime(2026, 12, 20, 21));
      expect(p.first.at, DateTime(2026, 12, 21, 18));
      expect(p.length, (reminderDays - 1) * 2);
    });

    test('follow-up off: one reminder a day', () {
      final p = plan(DateTime(2026, 12, 20, 9), followUp: false);
      expect(p.length, reminderDays);
      expect(p.every((r) => r.kind == ReminderKind.dose), isTrue);
    });

    test('crosses month and year ends', () {
      final p = plan(DateTime(2026, 12, 30, 9), followUp: false);
      expect(p[2].at, DateTime(2027, 1, 1, 18));
    });

    test('no valid time: nothing', () {
      expect(plan(DateTime(2026, 12, 20), at: ''), isEmpty);
      expect(plan(DateTime(2026, 12, 20), at: '25:00'), isEmpty);
    });

    test('ids are unique, stable and never the snooze id', () {
      final p = plan(DateTime(2026, 12, 20, 9));
      final ids = p.map((r) => r.id).toSet();
      expect(ids.length, p.length);
      expect(ids.contains(snoozeNotificationId), isFalse);
      expect(
        reminderId(DateTime(2026, 12, 20, 23, 59), ReminderKind.dose),
        reminderId(DateTime(2026, 12, 20), ReminderKind.dose),
      );
      expect(p.first.id, reminderId(DateTime(2026, 12, 20), ReminderKind.dose));
    });
  });
}
