import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../data/repositories.dart';
import '../../l10n/l10n.dart';
import '../../logic/dose_status.dart';
import '../../theme/app_theme.dart';
import '../../utils/combine.dart';
import '../../utils/format.dart';
import '../../widgets/app_card.dart';
import '../../widgets/today_doses.dart';
import '../profile.dart';

/// Tab 3: the user's medicines, their dose options and a month calendar.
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
    return StreamBuilder(
      stream: _data,
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final (profile, meds, logs) = snap.data!;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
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
            for (final med in meds) ...[
              _MedicationCard(
                medication: med,
                profile: profile,
                logs: logs
                    .where((e) => e.log.medicationId == med.id)
                    .map((e) => e.log)
                    .toList(),
              ),
              const SizedBox(height: 12),
            ],
            const SizedBox(height: 4),
            InlineNotice(icon: Icons.info_outline, text: l.medsFromProfile),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _openProfile,
                icon: const Icon(Icons.edit_outlined),
                label: Text(l.editProfile),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _MedicationCard extends StatelessWidget {
  const _MedicationCard({
    required this.medication,
    required this.profile,
    required this.logs,
  });

  final Medication medication;
  final UserProfile? profile;
  final List<MedicationLog> logs;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l;
    final doses = MedicationRepository.dosagesOf(medication);
    final scheduled = scheduledFor(medication, profile, DateTime.now());
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.medication_rounded,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(medication.name, style: theme.textTheme.titleLarge),
                    Text(
                      scheduled != null
                          ? l.everyDayAt(fmtTime(scheduled))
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
          if (medication.description != null) ...[
            const SizedBox(height: 12),
            Text(medication.description!, style: theme.textTheme.bodyMedium),
          ],
          const SizedBox(height: 12),
          Text(
            l.doseOptions(doses.map(fmtDose).join(' · ')),
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 8),
          _MonthCalendar(
            medication: medication,
            logs: logs,
            scheduled: scheduled,
          ),
        ],
      ),
    );
  }
}

enum _Day { taken, missed, pending, overdue, future, untracked }

/// A month of days: check = taken, cross = missed. Days before the medicine
/// was added are left blank. Move between months with the arrows.
class _MonthCalendar extends StatefulWidget {
  const _MonthCalendar({
    required this.medication,
    required this.logs,
    required this.scheduled,
  });

  final Medication medication;
  final List<MedicationLog> logs;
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

  _Day _stateOf(DateTime day, Set<DateTime> takenDays, DateTime now) {
    final today = dateOnly(now);
    if (takenDays.contains(day)) return _Day.taken;
    if (day.isAfter(today)) return _Day.future;
    if (day.isBefore(dateOnly(widget.medication.createdAt))) {
      return _Day.untracked;
    }
    if (day == today) {
      return switch (doseState(
        takenToday: false,
        scheduled: widget.scheduled,
        now: now,
      )) {
        DoseState.overdue => _Day.overdue,
        DoseState.missed => _Day.missed,
        _ => _Day.pending,
      };
    }
    return _Day.missed;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l;
    final status = StatusColors.of(context);
    final now = DateTime.now();
    final thisMonth = DateTime(now.year, now.month);

    final takenDays = {
      for (final log in widget.logs)
        if (log.taken) dateOnly(log.intakeDate),
    };

    final daysInMonth = DateUtils.getDaysInMonth(_month.year, _month.month);
    // Monday-first grid.
    final leading = (DateTime(_month.year, _month.month).weekday - 1) % 7;
    final days = [
      for (var d = 1; d <= daysInMonth; d++)
        DateTime(_month.year, _month.month, d),
    ];
    final states = {for (final d in days) d: _stateOf(d, takenDays, now)};
    final taken = states.values.where((s) => s == _Day.taken).length;
    final missed = states.values.where((s) => s == _Day.missed).length;

    final canBack = _month.isAfter(_firstMonth);
    final canForward = _month.isBefore(thisMonth);

    // Weekday initials, Monday first (2024-01-01 was a Monday).
    final weekdays = [
      for (var i = 0; i < 7; i++)
        DateFormat('EEEEE').format(DateTime(2024, 1, 1 + i)),
    ];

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
            IconButton(
              tooltip: l.previousMonth,
              onPressed: canBack
                  ? () => setState(
                      () => _month = DateTime(_month.year, _month.month - 1),
                    )
                  : null,
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            IconButton(
              tooltip: l.nextMonth,
              onPressed: canForward
                  ? () => setState(
                      () => _month = DateTime(_month.year, _month.month + 1),
                    )
                  : null,
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ExcludeSemantics(
          child: Row(
            children: [
              for (final w in weekdays)
                Expanded(
                  child: Center(
                    child: Text(
                      w,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 4,
          crossAxisSpacing: 4,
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
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 16,
          runSpacing: 4,
          children: [
            _Legend(
              icon: Icons.check_rounded,
              color: status.within,
              label: l.legendTaken,
            ),
            _Legend(
              icon: Icons.close_rounded,
              color: status.above,
              label: l.legendMissed,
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
  final _Day state;
  final bool isToday;
  final StatusColors status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l;
    final (
      Color? bg,
      Color fg,
      IconData? icon,
      String meaning,
    ) = switch (state) {
      _Day.taken => (
        status.within.withValues(alpha: 0.18),
        status.within,
        Icons.check_rounded,
        l.legendTaken,
      ),
      _Day.missed => (
        status.above.withValues(alpha: 0.14),
        status.above,
        Icons.close_rounded,
        l.legendMissed,
      ),
      _Day.overdue => (
        status.below.withValues(alpha: 0.14),
        status.below,
        Icons.schedule_rounded,
        l.dayOverdue,
      ),
      _Day.pending => (null, theme.colorScheme.onSurface, null, l.dayPending),
      _Day.future || _Day.untracked => (
        null,
        theme.colorScheme.onSurfaceVariant,
        null,
        l.dayNotTracked,
      ),
    };
    final large = MediaQuery.textScalerOf(context).scale(14) > 20;

    return Semantics(
      label: '${DateFormat('EEEE, d MMMM').format(day)}: $meaning',
      child: ExcludeSemantics(
        child: Container(
          decoration: BoxDecoration(
            color: bg,
            shape: BoxShape.circle,
            border: isToday
                ? Border.all(color: theme.colorScheme.primary, width: 2)
                : null,
          ),
          alignment: Alignment.center,
          // With very large text the number would not fit beside the icon:
          // show only the icon on marked days.
          child: icon != null && large
              ? Icon(icon, size: 18, color: fg)
              : FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${day.day}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: fg,
                            fontWeight: isToday
                                ? FontWeight.w800
                                : FontWeight.w500,
                          ),
                        ),
                        if (icon != null) Icon(icon, size: 14, color: fg),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.icon, required this.color, required this.label});
  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 18, color: color),
      const SizedBox(width: 4),
      Text(label, style: Theme.of(context).textTheme.bodySmall),
    ],
  );
}
