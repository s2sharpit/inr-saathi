import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../data/repositories.dart';
import '../../l10n/l10n.dart';
import '../../logic/ttr.dart';
import '../../theme/app_theme.dart';
import '../../theme/inr_band.dart';
import '../../utils/combine.dart';
import '../../utils/format.dart';
import '../../widgets/app_card.dart';
import '../../widgets/entry_sheets.dart';
import '../../widgets/glass.dart';
import '../../widgets/inr_chart.dart';

enum _Period {
  m1(30),
  m3(91),
  m6(182),
  y1(365),
  all(null);

  const _Period(this.days);
  final int? days;

  String label(AppLocalizations l) => switch (this) {
    m1 => l.period1m,
    m3 => l.period3m,
    m6 => l.period6m,
    y1 => l.period1y,
    all => l.periodAll,
  };
}

/// Tab 2: INR trend chart, time in range, and the list of readings.
class InrTab extends StatefulWidget {
  const InrTab({super.key});

  @override
  State<InrTab> createState() => _InrTabState();
}

class _InrTabState extends State<InrTab> {
  late final Stream<(UserProfile?, List<InrLog>)> _data;
  _Period _period = _Period.m3;

  @override
  void initState() {
    super.initState();
    final d = AppData.instance;
    _data = combineLatest([
      d.profile.watch(),
      d.inr.watch(),
    ], (v) => (v[0] as UserProfile?, v[1] as List<InrLog>));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l;
    return StreamBuilder(
      stream: _data,
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final (profile, readings) = snap.data!;
        final min = profile?.inrMin ?? 2.0;
        final max = profile?.inrMax ?? 3.0;

        if (readings.isEmpty) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(
              16,
              4,
              16,
              AppTheme.pageBottomPadding,
            ),
            children: [
              AppCard(
                child: EmptyState(
                  icon: Icons.show_chart_rounded,
                  title: l.noReadingsTitle,
                  message: l.trendEmptyMessage,
                  action: FilledButton.icon(
                    onPressed: () => showInrSheet(context),
                    icon: const Icon(Icons.add),
                    label: Text(l.addInr),
                  ),
                ),
              ),
            ],
          );
        }

        final days = _period.days;
        final cutoff = days == null
            ? null
            : DateTime.now().subtract(Duration(days: days));
        final inPeriod = cutoff == null
            ? readings
            : readings.where((r) => r.measuredAt.isAfter(cutoff)).toList();
        final ttr = rosendaalTtr(
          [for (final r in inPeriod) (at: r.measuredAt, value: r.value)],
          min,
          max,
        );

        final latest = readings.first;
        final prev = readings.length > 1 ? readings[1] : null;
        final band = InrBand.of(latest.value, min, max);
        final inRange = inPeriod
            .where((r) => InrBand.of(r.value, min, max) == InrBand.within)
            .length;

        // Group readings (newest first) by month.
        final months = <DateTime, List<InrLog>>{};
        for (final r in readings) {
          months
              .putIfAbsent(
                DateTime(r.measuredAt.year, r.measuredAt.month),
                () => [],
              )
              .add(r);
        }

        return ListView(
          // Extra bottom space so the Add INR button never hides a reading.
          padding: const EdgeInsets.fromLTRB(
            16,
            4,
            16,
            AppTheme.pageBottomPadding + 72,
          ),
          children: [
            _PeriodPicker(
              selected: _period,
              onChanged: (p) => setState(() => _period = p),
            ),
            const SizedBox(height: 14),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.latestOn(fmtDate(latest.measuredAt)),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        fmtInr(latest.value),
                        style: theme.textTheme.displaySmall?.copyWith(
                          height: 1,
                        ),
                      ),
                      const SizedBox(width: 10),
                      if (prev != null)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              _change(l, latest, prev),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        )
                      else
                        const Spacer(),
                      StatusPill(band),
                    ],
                  ),
                  const SizedBox(height: 18),
                  InrChart(readings: inPeriod, min: min, max: max),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: StatTile(
                    glass: true,
                    value: ttr == null ? '–' : '${(ttr * 100).round()}%',
                    label: l.timeInRange,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatTile(
                    glass: true,
                    value: '$inRange/${inPeriod.length}',
                    label: l.bandWithin,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatTile(
                    glass: true,
                    value: '${fmtInr(min)}–${fmtInr(max)}',
                    label: l.target,
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
              child: Text(
                ttr == null ? l.ttrNeedsTwo : l.ttrExplained,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: 20),
            SectionTitle(
              l.allReadings,
              trailing: Text(
                l.tapToEdit,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            for (final entry in months.entries) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 4, 6, 8),
                child: Text(
                  DateFormat('MMMM y').format(entry.key).toUpperCase(),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              AppCard(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  children: [
                    for (var i = 0; i < entry.value.length; i++) ...[
                      if (i > 0) const Divider(indent: 70, endIndent: 16),
                      _ReadingTile(reading: entry.value[i], min: min, max: max),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
          ],
        );
      },
    );
  }

  static String _change(AppLocalizations l, InrLog latest, InrLog prev) {
    final diff = ((latest.value - prev.value) * 10).round() / 10;
    final p = fmtInr(prev.value);
    final date = fmtShortDate(prev.measuredAt);
    if (diff > 0) return l.trendUp(fmtInr(diff), p, date);
    if (diff < 0) return l.trendDown(fmtInr(-diff), p, date);
    return l.trendSame(p, date);
  }
}

/// 1M / 3M / 6M / 1Y / All. Full width normally; scrolls sideways when the
/// font is so large the five segments can't fit.
class _PeriodPicker extends StatelessWidget {
  const _PeriodPicker({required this.selected, required this.onChanged});
  final _Period selected;
  final ValueChanged<_Period> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final button = SegmentedButton<_Period>(
      showSelectedIcon: false,
      segments: [
        for (final p in _Period.values)
          ButtonSegment(value: p, label: Text(p.label(l))),
      ],
      selected: {selected},
      onSelectionChanged: (s) => onChanged(s.first),
    );
    if (MediaQuery.textScalerOf(context).scale(16) > 24) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: button,
      );
    }
    return SizedBox(width: double.infinity, child: button);
  }
}

class _ReadingTile extends StatelessWidget {
  const _ReadingTile({
    required this.reading,
    required this.min,
    required this.max,
  });
  final InrLog reading;
  final double min;
  final double max;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l;
    final band = InrBand.of(reading.value, min, max);
    final color = band.colorOf(context);
    final hasNote = (reading.notes ?? '').trim().isNotEmpty;
    return InkWell(
      onTap: () => showInrSheet(context, existing: reading),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
        child: Row(
          children: [
            IconTile(icon: band.icon, color: color, size: 42, radius: 14),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fmtInr(reading.value),
                    style: theme.textTheme.titleMedium?.copyWith(fontSize: 17),
                  ),
                  Text(
                    band.label(l),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            if (hasNote) ...[
              Icon(
                Icons.sticky_note_2_outlined,
                size: 18,
                color: theme.colorScheme.onSurfaceVariant,
                semanticLabel: l.hasNote,
              ),
              const SizedBox(width: 8),
            ],
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  fmtShortDate(reading.measuredAt),
                  style: theme.textTheme.bodyMedium,
                ),
                Text(
                  fmtTime(reading.measuredAt),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: theme.colorScheme.onSurfaceVariant,
              semanticLabel: l.edit,
            ),
          ],
        ),
      ),
    );
  }
}
