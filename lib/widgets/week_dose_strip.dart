import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../data/repositories.dart';
import '../l10n/l10n.dart';
import '../logic/dose_status.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import 'app_card.dart';
import 'glass.dart';
import 'today_doses.dart';

/// "This week": Monday–Sunday circles for one medicine's doses.
class WeekDoseStrip extends StatelessWidget {
  const WeekDoseStrip({
    super.key,
    required this.medication,
    required this.logs,
    required this.profile,
    required this.now,
  });

  final Medication medication;

  /// This medication's logs.
  final List<MedicationLog> logs;
  final UserProfile? profile;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l;
    final status = StatusColors.of(context);
    final scheme = theme.colorScheme;

    final today = dateOnly(now);
    final monday = today.subtract(Duration(days: today.weekday - 1));
    final days = [
      for (var i = 0; i < 7; i++)
        DateTime(monday.year, monday.month, monday.day + i),
    ];
    final takenDays = {
      for (final log in logs)
        if (log.taken) dateOnly(log.intakeDate),
    };
    final scheduled = scheduledFor(medication, profile, now);
    final states = [
      for (final d in days)
        dayState(
          day: d,
          takenDays: takenDays,
          trackedSince: medication.createdAt,
          scheduled: scheduled,
          now: now,
        ),
    ];
    final taken = states.where((s) => s == DayState.taken).length;
    final counted = states
        .where(
          (s) =>
              s == DayState.taken ||
              s == DayState.missed ||
              s == DayState.overdue ||
              s == DayState.pending,
        )
        .length;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(l.thisWeek, style: theme.textTheme.titleMedium),
              ),
              Text(
                l.dosesTakenOf(taken, counted),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: _Day(
                    day: days[i],
                    state: states[i],
                    isToday: days[i] == today,
                    status: status,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({
    required this.day,
    required this.state,
    required this.isToday,
    required this.status,
  });

  final DateTime day;
  final DayState state;
  final bool isToday;
  final StatusColors status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l;
    final scheme = theme.colorScheme;
    const size = 36.0;
    final meaning = switch (state) {
      DayState.taken => l.legendTaken,
      DayState.missed => l.legendMissed,
      DayState.overdue => l.dayOverdue,
      DayState.pending => l.dayPending,
      DayState.future || DayState.untracked => l.dayNotTracked,
    };

    final Widget circle = switch (state) {
      DayState.taken => Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: AppColors.accentGradient,
        ),
        child: const Icon(Icons.check_rounded, size: 20, color: Colors.white),
      ),
      DayState.missed || DayState.overdue => CustomPaint(
        painter: DashedCirclePainter(
          state == DayState.missed ? status.above : status.below,
          fill: (state == DayState.missed ? status.above : status.below)
              .withValues(alpha: 0.08),
        ),
        child: SizedBox.square(
          dimension: size,
          child: Icon(
            state == DayState.missed
                ? Icons.close_rounded
                : Icons.schedule_rounded,
            size: 18,
            color: state == DayState.missed ? status.above : status.below,
          ),
        ),
      ),
      DayState.pending => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: scheme.primary, width: 2),
        ),
        child: Center(
          child: Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: scheme.primary,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
      DayState.future || DayState.untracked => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: GlassTokens.of(context).tileFill,
        ),
      ),
    };

    return Semantics(
      label: '${DateFormat('EEEE').format(day)}: $meaning',
      excludeSemantics: true,
      child: Column(
        children: [
          Text(
            DateFormat('EEEEE').format(day),
            style: theme.textTheme.labelSmall?.copyWith(
              color: isToday ? scheme.primary : scheme.onSurfaceVariant,
              fontWeight: isToday ? FontWeight.w800 : null,
            ),
          ),
          const SizedBox(height: 8),
          circle,
        ],
      ),
    );
  }
}
