import 'package:intl/intl.dart' show DateFormat;

import '../l10n/l10n.dart';

// Date formats use Intl.defaultLocale, which main.dart sets to the app's
// language, so month and day names follow it.

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

int daysAgo(DateTime d, [DateTime? now]) =>
    dateOnly(now ?? DateTime.now()).difference(dateOnly(d)).inDays;

bool sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// "18 Dec 2026"
String fmtDate(DateTime d) => DateFormat('d MMM y').format(d);

/// "18 Dec"
String fmtShortDate(DateTime d) => DateFormat('d MMM').format(d);

/// "8:30 PM"
String fmtTime(DateTime d) => DateFormat.jm().format(d);

/// "18 Dec 2026, 8:30 PM"
String fmtDateTime(DateTime d) => '${fmtDate(d)}, ${fmtTime(d)}';

/// "Today", "Yesterday", "5 days ago"
String fmtRelativeDay(AppLocalizations l, DateTime d) {
  final n = daysAgo(d);
  if (n <= 0) return l.today;
  if (n == 1) return l.yesterday;
  return l.daysAgo(n);
}

/// Day header for timelines: "Today", "Yesterday", "Monday, 14 Dec 2026"
String fmtDayHeader(AppLocalizations l, DateTime d) {
  final n = daysAgo(d);
  if (n == 0) return l.today;
  if (n == 1) return l.yesterday;
  return DateFormat('EEEE, d MMM y').format(d);
}

/// "2.5"
String fmtInr(double v) => v.toStringAsFixed(1);

/// "3 mg", "3.5 mg"
String fmtDose(double mg) =>
    '${mg == mg.roundToDouble() ? mg.toStringAsFixed(0) : mg.toString()} mg';

/// "18:00" -> "6:00 PM". Returns the input unchanged if it can't be parsed.
String fmtClock(String hhmm) {
  final parts = hhmm.split(':');
  if (parts.length != 2) return hhmm;
  final h = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  if (h == null || m == null) return hhmm;
  return fmtTime(DateTime(2000, 1, 1, h, m));
}

/// "2 h 10 min", "45 min"
String fmtDuration(AppLocalizations l, Duration d) {
  final h = d.inHours;
  final m = d.inMinutes % 60;
  if (h == 0) return l.durationMinutes(m);
  if (m == 0) return l.durationHours(h);
  return l.durationHoursMinutes(h, m);
}

/// "Good morning" / "Good afternoon" / "Good evening"
String greeting(AppLocalizations l, [DateTime? now]) {
  final h = (now ?? DateTime.now()).hour;
  if (h < 12) return l.greetingMorning;
  if (h < 17) return l.greetingAfternoon;
  return l.greetingEvening;
}
