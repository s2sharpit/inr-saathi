import 'package:flutter/material.dart';

import '../../data/repositories.dart';
import '../../l10n/l10n.dart';
import '../../logic/ttr.dart';
import '../../theme/inr_band.dart';
import '../../utils/combine.dart';
import '../../utils/format.dart';
import '../../widgets/app_card.dart';
import '../../widgets/entry_sheets.dart';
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
            padding: const EdgeInsets.all(16),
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

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.trend, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 12),
                  _PeriodPicker(
                    selected: _period,
                    onChanged: (p) => setState(() => _period = p),
                  ),
                  const SizedBox(height: 20),
                  InrChart(readings: inPeriod, min: min, max: max),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 24,
                    runSpacing: 12,
                    children: [
                      _Stat(
                        label: l.timeInRange,
                        value: ttr == null ? '–' : '${(ttr * 100).round()}%',
                      ),
                      _Stat(
                        label: l.readingsCount,
                        value: '${inPeriod.length}',
                      ),
                      _Stat(
                        label: l.target,
                        value: '${fmtInr(min)}–${fmtInr(max)}',
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    ttr == null ? l.ttrNeedsTwo : l.ttrExplained,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SectionTitle(l.allReadings),
            Card(
              child: Column(
                children: [
                  for (var i = 0; i < readings.length; i++) ...[
                    if (i > 0) const Divider(indent: 72),
                    _ReadingTile(reading: readings[i], min: min, max: max),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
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

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: theme.textTheme.titleLarge),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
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
    return ListTile(
      onTap: () => showInrSheet(context, existing: reading),
      contentPadding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
      leading: CircleAvatar(
        radius: 22,
        backgroundColor: color.withValues(alpha: 0.12),
        child: Icon(band.icon, color: color),
      ),
      title: Text(
        fmtInr(reading.value),
        style: theme.textTheme.titleLarge?.copyWith(color: color),
      ),
      subtitle: Text(
        '${band.label(l)} · ${fmtDateTime(reading.measuredAt)}',
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      trailing: Icon(Icons.chevron_right_rounded, semanticLabel: l.edit),
    );
  }
}
