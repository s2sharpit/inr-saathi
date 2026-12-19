import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../data/repositories.dart';
import '../../l10n/l10n.dart';
import '../../logic/dose_status.dart';
import '../../theme/app_theme.dart';
import '../../utils/combine.dart';
import '../../utils/format.dart';
import '../../widgets/app_card.dart';
import '../../widgets/entry_sheets.dart';
import '../../widgets/glass.dart';
import '../../widgets/today_doses.dart';
import '../profile.dart';

/// Tab 3: the user's medicines, this month's adherence and a month calendar.
class MedsTab extends StatefulWidget {
  const MedsTab({super.key});

  @override
  State<MedsTab> createState() => _MedsTabState();
}

class _MedsTabState extends State<MedsTab> {
  late final Stream<(UserProfile?, List<Medication>, List<MedicationLogEntry>)>
  _data;

  @override
  void initState() {
    super.initState();
    final d = AppData.instance;
    _data = combineLatest(
      [d.profile.watch(), d.medications.watch(), d.medications.watchLogs()],
      (v) => (
        v[0] as UserProfile?,
        v[1] as List<Medication>,
        v[2] as List<MedicationLogEntry>,
      ),
    );
  }

  void _openProfile() => Navigator.of(
    context,
  ).push(MaterialPageRoute(builder: (_) => const ProfileScreen()));

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final theme = Theme.of(context);
    return StreamBuilder(
      stream: _data,
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final (profile, meds, logs) = snap.data!;

        return ListView(
          padding: const EdgeInsets.fromLTRB(
            16,
            4,
            16,
            AppTheme.pageBottomPadding,
          ),
          children: [
            if (meds.isEmpty)
              AppCard(
                child: EmptyState(
                  icon: Icons.medication_outlined,
                  title: l.noMedicinesTitle,
                  message: l.noMedicinesMessage,
                  action: FilledButton(
                    onPressed: _openProfile,
                    child: Text(l.openProfile),
                  ),
                ),
              ),
            for (final med in meds)
              _MedicationSection(
                medication: med,
                profile: profile,
                logs: logs
                    .where((e) => e.log.medicationId == med.id)
                    .map((e) => e.log)
                    .toList(),
              ),
            AppCard(
              padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l.medsFromProfile,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.35,
                      ),
                    ),
                  ),
                  TextButton(onPressed: _openProfile, child: Text(l.edit)),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Medicine card, adherence card and calendar for one medication.
class _MedicationSection extends StatelessWidget {
  const _MedicationSection({
    required this.medication,
    required this.profile,
    required this.logs,
  });

  final Medication medication;
  final UserProfile? profile;
  final List<MedicationLog> logs;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final scheduled = scheduledFor(medication, profile, now);
    final takenDays = {
      for (final log in logs)
        if (log.taken) dateOnly(log.intakeDate),
    };
    final adherence = adherenceFor(
      month: DateTime(now.year, now.month),
      takenDays: takenDays,
      trackedSince: medication.createdAt,
      scheduled: scheduled,
      now: now,
    );
    return Column(
      children: [
        _MedicationCard(
          medication: medication,
          logs: logs,
          scheduled: scheduled,
          now: now,
        ),
        const SizedBox(height: 12),
        _AdherenceCard(adherence: adherence, now: now),
        const SizedBox(height: 12),
        AppCard(
          child: _MonthCalendar(
            medication: medication,
            logs: logs,
            takenDays: takenDays,
            scheduled: scheduled,
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _MedicationCard extends StatelessWidget {
  const _MedicationCard({
    required this.medication,
    required this.logs,
    required this.scheduled,
    required this.now,
  });

  final Medication medication;
  final List<MedicationLog> logs;
  final DateTime? scheduled;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l;
    final status = StatusColors.of(context);
    final doses = MedicationRepository.dosagesOf(medication);

    MedicationLog? latest(Iterable<MedicationLog> it) => it.isEmpty
        ? null
        : it.reduce((a, b) => a.intakeDate.isAfter(b.intakeDate) ? a : b);
    final takenToday = latest(
      logs.where((g) => g.taken && sameDay(g.intakeDate, now)),
    );
    // Highlight today's dose, or else the dose last taken.
    final highlight =
        (takenToday ?? latest(logs.where((g) => g.taken)))?.dosage;

    final state = doseState(
      takenToday: takenToday != null,
      scheduled: scheduled,
      now: now,
    );
    final (Color color, String text) = switch (state) {
      DoseState.taken => (
        status.within,
        l.takenDoseAt(
          fmtDose(takenToday!.dosage),
          fmtTime(takenToday.intakeDate),
        ),
      ),
      DoseState.overdue => (
        status.below,
        l.doseOverdue(fmtDuration(l, now.difference(scheduled!))),
      ),
      DoseState.missed => (status.above, l.legendMissed),
      DoseState.due => (
        theme.colorScheme.onSurfaceVariant,
        scheduled != null
            ? l.doseDueAt(fmtTime(scheduled!))
            : l.doseNotTakenYet,
      ),
    };

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const IconTile(icon: Icons.medication_rounded, size: 54),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(medication.name, style: theme.textTheme.titleLarge),
                    const SizedBox(height: 2),
                    Text(
                      scheduled != null
                          ? l.everyDayAt(fmtTime(scheduled!))
                          : l.noDoseTime,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (medication.description != null &&
              medication.description!.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(medication.description!, style: theme.textTheme.bodyMedium),
          ],
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.09),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Text(l.todaysDose, style: theme.textTheme.bodyMedium),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    text,
                    textAlign: TextAlign.end,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  l.doseOptionsTitle,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () => showDoseOptionsSheet(context, medication),
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: Text(l.edit),
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final mg in doses)
                _DoseChip(label: fmtDose(mg), selected: mg == highlight),
            ],
          ),
        ],
      ),
    );
  }
}

class _DoseChip extends StatelessWidget {
  const _DoseChip({required this.label, required this.selected});
  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      decoration: BoxDecoration(
        gradient: selected ? AppColors.accentGradient : null,
        color: selected ? null : GlassTokens.of(context).tileFill,
        borderRadius: BorderRadius.circular(40),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelLarge?.copyWith(
          color: selected ? Colors.white : theme.colorScheme.onSurface,
        ),
      ),
    );
  }
}

/// This month's share of doses taken, with taken / missed / streak.
class _AdherenceCard extends StatelessWidget {
  const _AdherenceCard({required this.adherence, required this.now});
  final Adherence adherence;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l;
    final status = StatusColors.of(context);
    final rate = adherence.rate;
    final percent = rate == null ? '–' : '${(rate * 100).round()}%';
    return AppCard(
      child: Row(
        children: [
          Semantics(
            label: l.adherenceSemantics(percent),
            excludeSemantics: true,
            child: SizedBox(
              width: 92,
              height: 92,
              child: CustomPaint(
                painter: _ProgressRingPainter(
                  value: rate ?? 0,
                  track: theme.colorScheme.primary.withValues(alpha: 0.12),
                ),
                child: Center(
                  child: Text(
                    percent,
                    style: theme.textTheme.titleLarge?.copyWith(fontSize: 22),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.monthSoFar(DateFormat('MMMM').format(now)),
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                _AdherenceRow(
                  color: status.within,
                  label: l.legendTaken,
                  value: '${adherence.taken}',
                ),
                _AdherenceRow(
                  color: status.above,
                  label: l.legendMissed,
                  value: '${adherence.missed}',
                ),
                _AdherenceRow(
                  color: theme.colorScheme.primary,
                  label: l.currentStreak,
                  value: l.dayCount(adherence.streak),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AdherenceRow extends StatelessWidget {
  const _AdherenceRow({
    required this.color,
    required this.label,
    required this.value,
  });
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Text(value, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _ProgressRingPainter extends CustomPainter {
  _ProgressRingPainter({required this.value, required this.track});
  final double value;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 10.0;
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(stroke / 2);
    canvas.drawArc(
      arcRect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
    if (value <= 0) return;
    canvas.drawArc(
      arcRect,
      -math.pi / 2,
      math.pi * 2 * value.clamp(0.0, 1.0),
      false,
      Paint()
        ..shader = AppColors.accentGradient.createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = stroke,
    );
  }

  @override
  bool shouldRepaint(_ProgressRingPainter old) =>
      old.value != value || old.track != track;
}

/// A month of days: check = taken, cross = missed. Days before the medicine
/// was added are left blank. Move between months with the arrows.
class _MonthCalendar extends StatefulWidget {
  const _MonthCalendar({
    required this.medication,
    required this.logs,
    required this.takenDays,
    required this.scheduled,
  });

  final Medication medication;
  final List<MedicationLog> logs;
  final Set<DateTime> takenDays;
  final DateTime? scheduled;

  @override
  State<_MonthCalendar> createState() => _MonthCalendarState();
}

class _MonthCalendarState extends State<_MonthCalendar> {
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month);
  }

  DateTime get _firstMonth {
    final c = widget.medication.createdAt;
    final first = widget.logs.isEmpty
        ? c
        : widget.logs
              .map((l) => l.intakeDate)
              .reduce((a, b) => a.isBefore(b) ? a : b);
    final start = first.isBefore(c) ? first : c;
    return DateTime(start.year, start.month);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l;
    final status = StatusColors.of(context);
    final now = DateTime.now();
    final thisMonth = DateTime(now.year, now.month);

    final daysInMonth = DateUtils.getDaysInMonth(_month.year, _month.month);
    // Monday-first grid.
    final leading = (DateTime(_month.year, _month.month).weekday - 1) % 7;
    final days = [
      for (var d = 1; d <= daysInMonth; d++)
        DateTime(_month.year, _month.month, d),
    ];
    final states = {
      for (final d in days)
        d: dayState(
          day: d,
          takenDays: widget.takenDays,
          trackedSince: widget.medication.createdAt,
          scheduled: widget.scheduled,
          now: now,
        ),
    };
    final taken = states.values.where((s) => s == DayState.taken).length;
    final missed = states.values.where((s) => s == DayState.missed).length;

    final canBack = _month.isAfter(_firstMonth);
    final canForward = _month.isBefore(thisMonth);

    // Weekday initials, Monday first (2024-01-01 was a Monday).
    final weekdays = [
      for (var i = 0; i < 7; i++)
        DateFormat('EEEEE').format(DateTime(2024, 1, 1 + i)),
    ];

    Widget arrow(IconData icon, String tip, VoidCallback? onTap) =>
        IconButton.filledTonal(
          tooltip: tip,
          onPressed: onTap,
          style: IconButton.styleFrom(
            backgroundColor: GlassTokens.of(context).tileFill,
          ),
          icon: Icon(icon),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                DateFormat('MMMM y').format(_month),
                style: theme.textTheme.titleMedium,
              ),
            ),
            arrow(
              Icons.chevron_left_rounded,
              l.previousMonth,
              canBack
                  ? () => setState(
                      () => _month = DateTime(_month.year, _month.month - 1),
                    )
                  : null,
            ),
            const SizedBox(width: 4),
            arrow(
              Icons.chevron_right_rounded,
              l.nextMonth,
              canForward
                  ? () => setState(
                      () => _month = DateTime(_month.year, _month.month + 1),
                    )
                  : null,
            ),
          ],
        ),
        const SizedBox(height: 10),
        ExcludeSemantics(
          child: Row(
            children: [
              for (final w in weekdays)
                Expanded(
                  child: Center(
                    child: Text(
                      w,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 6,
          crossAxisSpacing: 6,
          children: [
            for (var i = 0; i < leading; i++) const SizedBox.shrink(),
            for (final d in days)
              _DayCell(
                day: d,
                state: states[d]!,
                isToday: sameDay(d, now),
                status: status,
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          l.monthSummary(taken, missed),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 16,
          runSpacing: 6,
          children: [
            _Legend(swatch: const _Swatch.gradient(), label: l.legendTaken),
            _Legend(
              swatch: _Swatch.ring(status.above, dashed: true),
              label: l.legendMissed,
            ),
            _Legend(
              swatch: _Swatch.ring(theme.colorScheme.primary),
              label: l.today,
            ),
          ],
        ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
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
    final meaning = switch (state) {
      DayState.taken => l.legendTaken,
      DayState.missed => l.legendMissed,
      DayState.overdue => l.dayOverdue,
      DayState.pending => l.dayPending,
      DayState.future || DayState.untracked => l.dayNotTracked,
    };
    final (Color fg, IconData? icon) = switch (state) {
      DayState.taken => (Colors.white, Icons.check_rounded),
      DayState.missed => (status.above, Icons.close_rounded),
      DayState.overdue => (status.below, Icons.schedule_rounded),
      DayState.pending => (scheme.primary, null),
      DayState.future || DayState.untracked => (
        scheme.onSurfaceVariant.withValues(alpha: 0.6),
        null,
      ),
    };
    final large = MediaQuery.textScalerOf(context).scale(14) > 20;

    final Widget label = icon != null && large
        ? Icon(icon, size: 18, color: fg)
        : FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: Text(
                '${day.day}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: fg,
                  fontWeight: state == DayState.taken || isToday
                      ? FontWeight.w700
                      : FontWeight.w500,
                ),
              ),
            ),
          );

    return Semantics(
      label: '${DateFormat('EEEE, d MMMM').format(day)}: $meaning',
      child: ExcludeSemantics(
        child: CustomPaint(
          painter: switch (state) {
            DayState.missed => DashedCirclePainter(
              status.above,
              fill: status.above.withValues(alpha: 0.08),
            ),
            DayState.overdue => DashedCirclePainter(
              status.below,
              fill: status.below.withValues(alpha: 0.08),
            ),
            _ => null,
          },
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: state == DayState.taken
                  ? AppColors.accentGradient
                  : null,
              border: isToday && state != DayState.taken
                  ? Border.all(color: scheme.primary, width: 2)
                  : null,
            ),
            child: label,
          ),
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch.gradient() : color = null, dashed = false;
  const _Swatch.ring(Color this.color, {this.dashed = false});
  final Color? color;
  final bool dashed;

  @override
  Widget build(BuildContext context) {
    const size = 16.0;
    if (color == null) {
      return Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: AppColors.accentGradient,
        ),
      );
    }
    if (dashed) {
      return CustomPaint(
        size: const Size.square(size),
        painter: DashedCirclePainter(color!),
      );
    }
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color!, width: 2),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.swatch, required this.label});
  final Widget swatch;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      swatch,
      const SizedBox(width: 6),
      Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    ],
  );
}
