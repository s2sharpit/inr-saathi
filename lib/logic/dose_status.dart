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
