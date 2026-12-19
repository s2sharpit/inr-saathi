/// Status of today's dose for one medication (PRD FR-5).
enum DoseState {
  /// Marked as taken today.
  taken,

  /// Scheduled time not reached yet (or no scheduled time set).
  due,

  /// Past the scheduled time, still within the grace window.
  overdue,

  /// More than [missedAfter] past the scheduled time and not taken.
  missed,
}

/// A dose not marked within this time after its scheduled time is "missed".
const missedAfter = Duration(hours: 4);

/// Parses "HH:mm" into today's date-time, or null if it isn't valid.
DateTime? scheduledToday(String hhmm, DateTime now) {
  final parts = hhmm.split(':');
  if (parts.length != 2) return null;
  final h = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  if (h == null || m == null || h < 0 || h > 23 || m < 0 || m > 59) return null;
  return DateTime(now.year, now.month, now.day, h, m);
}

DoseState doseState({
  required bool takenToday,
  required DateTime? scheduled,
  required DateTime now,
}) {
  if (takenToday) return DoseState.taken;
  if (scheduled == null || now.isBefore(scheduled)) return DoseState.due;
  if (now.difference(scheduled) >= missedAfter) return DoseState.missed;
  return DoseState.overdue;
}

/// How one calendar day looks for a medication (calendar and week strip).
enum DayState { taken, missed, pending, overdue, future, untracked }

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// State of [day] given the days a dose was marked [takenDays] (date-only
/// values), when the medicine was added ([trackedSince]) and today's
/// [scheduled] time.
DayState dayState({
  required DateTime day,
  required Set<DateTime> takenDays,
  required DateTime trackedSince,
  required DateTime? scheduled,
  required DateTime now,
}) {
  final d = _dateOnly(day);
  final today = _dateOnly(now);
  if (takenDays.contains(d)) return DayState.taken;
  if (d.isAfter(today)) return DayState.future;
  if (d.isBefore(_dateOnly(trackedSince))) return DayState.untracked;
  if (d == today) {
    return switch (doseState(
      takenToday: false,
      scheduled: scheduled,
      now: now,
    )) {
      DoseState.overdue => DayState.overdue,
      DoseState.missed => DayState.missed,
      _ => DayState.pending,
    };
  }
  return DayState.missed;
}

/// Taken / missed counts and the current streak of taken days for one
/// month (or the days of it so far).
class Adherence {
  const Adherence({
    required this.taken,
    required this.missed,
    required this.streak,
  });

  final int taken;
  final int missed;

  /// Consecutive taken days ending today, or yesterday if today's dose is
  /// still to come.
  final int streak;

  /// Share of decided days that were taken, 0–1; null when none yet.
  double? get rate => taken + missed == 0 ? null : taken / (taken + missed);
}

Adherence adherenceFor({
  required DateTime month,
  required Set<DateTime> takenDays,
  required DateTime trackedSince,
  required DateTime? scheduled,
  required DateTime now,
}) {
  DayState at(DateTime d) => dayState(
    day: d,
    takenDays: takenDays,
    trackedSince: trackedSince,
    scheduled: scheduled,
    now: now,
  );
  var taken = 0, missed = 0;
  final last = DateTime(month.year, month.month + 1, 0).day;
  for (var i = 1; i <= last; i++) {
    switch (at(DateTime(month.year, month.month, i))) {
      case DayState.taken:
        taken++;
      case DayState.missed:
        missed++;
      default:
    }
  }
  var streak = 0;
  var d = _dateOnly(now);
  if (at(d) != DayState.taken) d = d.subtract(const Duration(days: 1));
  while (takenDays.contains(d)) {
    streak++;
    d = DateTime(d.year, d.month, d.day - 1);
  }
  return Adherence(taken: taken, missed: missed, streak: streak);
}
