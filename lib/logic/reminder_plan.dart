import 'dose_status.dart' show scheduledToday;

/// Kind of a scheduled dose notification.
enum ReminderKind { dose, followUp }

/// How long after the dose time the follow-up reminder comes.
const followUpAfter = Duration(hours: 1);

/// How far ahead reminders are scheduled. Every app start, dose action and
/// profile change schedules this window again, so it never runs out for
/// anyone who uses the app or its notification buttons.
const reminderDays = 30;

/// Fixed id of a snoozed reminder (there is at most one).
const snoozeNotificationId = 1;

/// One notification to schedule.
class PlannedReminder {
  const PlannedReminder(this.id, this.at, this.kind, this.day);
  final int id;
  final DateTime at;
  final ReminderKind kind;

  /// Date of the dose this reminder is for.
  final DateTime day;

  @override
  String toString() => 'PlannedReminder($id, $at, $kind)';
}

/// Stable id for [kind] on [day]: the same dose always gets the same id, so
/// it can be cancelled when the dose is marked.
int reminderId(DateTime day, ReminderKind kind) {
  final d = DateTime.utc(day.year, day.month, day.day);
  final dayNumber = d.difference(DateTime.utc(2024)).inDays;
  return 1000 + dayNumber * 2 + kind.index;
}

/// Reminders for the next [reminderDays] days of a daily dose at [hhmm]
/// ("18:00"). Skips today when [takenToday], and anything already past.
List<PlannedReminder> planReminders({
  required String hhmm,
  required DateTime now,
  required bool takenToday,
  required bool followUp,
}) {
  final todayAt = scheduledToday(hhmm, now);
  if (todayAt == null) return const [];
  final plan = <PlannedReminder>[];
  for (var i = 0; i < reminderDays; i++) {
    if (i == 0 && takenToday) continue;
    // Calendar arithmetic, so DST changes keep the wall-clock time.
    final at = DateTime(
      todayAt.year,
      todayAt.month,
      todayAt.day + i,
      todayAt.hour,
      todayAt.minute,
    );
    final day = DateTime(at.year, at.month, at.day);
    if (at.isAfter(now)) {
      plan.add(
        PlannedReminder(
          reminderId(day, ReminderKind.dose),
          at,
          ReminderKind.dose,
          day,
        ),
      );
    }
    final again = at.add(followUpAfter);
    if (followUp && again.isAfter(now)) {
      plan.add(
        PlannedReminder(
          reminderId(day, ReminderKind.followUp),
          again,
          ReminderKind.followUp,
          day,
        ),
      );
    }
  }
  return plan;
}
