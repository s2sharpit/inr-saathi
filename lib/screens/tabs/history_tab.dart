import 'package:flutter/material.dart';

import '../../data/repositories.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../../theme/inr_band.dart';
import '../../utils/combine.dart';
import '../../utils/format.dart';
import '../../widgets/app_card.dart';
import '../../widgets/entry_sheets.dart';
import '../../widgets/glass.dart';

enum _Filter {
  all,
  inr,
  doses,
  notes;

  String label(AppLocalizations l) => switch (this) {
    all => l.filterAll,
    inr => l.filterInr,
    doses => l.filterDoses,
    notes => l.filterNotes,
  };
}

/// One row in the timeline; [source] is the record it came from, for editing.
class _Entry {
  _Entry(this.at, this.type, this.source);

  final DateTime at;
  final _Filter type;
  final Object source;
}

class _HistoryData {
  _HistoryData(this.min, this.max, this.entries);
  final double min;
  final double max;
  final List<_Entry> entries;
}

/// Tab 4: one timeline of readings, doses and notes, grouped by day (FR-9).
/// Tap an entry to edit or delete it.
class HistoryTab extends StatefulWidget {
  const HistoryTab({super.key});

  @override
  State<HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends State<HistoryTab> {
  late final Stream<_HistoryData> _data;
  _Filter _filter = _Filter.all;

  @override
  void initState() {
    super.initState();
    final d = AppData.instance;
    _data = combineLatest(
      [
        d.profile.watch(),
        d.inr.watch(),
        d.medications.watchLogs(),
        d.notes.watch(),
      ],
      (v) {
        final profile = v[0] as UserProfile?;
        final entries = <_Entry>[
          for (final r in v[1] as List<InrLog>)
            _Entry(r.measuredAt, _Filter.inr, r),
          for (final e in v[2] as List<MedicationLogEntry>)
            _Entry(e.log.intakeDate, _Filter.doses, e),
          for (final n in v[3] as List<HealthNote>)
            _Entry(n.createdAt, _Filter.notes, n),
        ]..sort((a, b) => b.at.compareTo(a.at));
        return _HistoryData(
          profile?.inrMin ?? 2.0,
          profile?.inrMax ?? 3.0,
          entries,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return StreamBuilder<_HistoryData>(
      stream: _data,
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final data = snap.data!;
        final shown = _filter == _Filter.all
            ? data.entries
            : data.entries.where((e) => e.type == _filter).toList();

        // Group by calendar day, newest first.
        final groups = <DateTime, List<_Entry>>{};
        for (final e in shown) {
          groups.putIfAbsent(dateOnly(e.at), () => []).add(e);
        }

        final picker = SegmentedButton<_Filter>(
          showSelectedIcon: false,
          segments: [
            for (final f in _Filter.values)
              ButtonSegment(value: f, label: Text(f.label(l))),
          ],
          selected: {_filter},
          onSelectionChanged: (s) => setState(() => _filter = s.first),
        );

        return ListView(
          padding: const EdgeInsets.fromLTRB(
            16,
            4,
            16,
            AppTheme.pageBottomPadding,
          ),
          children: [
            if (MediaQuery.textScalerOf(context).scale(16) > 24)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: picker,
              )
            else
              SizedBox(width: double.infinity, child: picker),
            const SizedBox(height: 8),
            if (shown.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: AppCard(
                  child: EmptyState(
                    icon: Icons.history_rounded,
                    title: l.historyEmptyTitle,
                    message: l.historyEmptyMessage,
                  ),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.only(left: 4, top: 4),
                child: Text(
                  l.historyTapHint,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            for (final day in groups.entries) ...[
              SectionTitle(fmtDayHeader(l, day.key)),
              AppCard(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  children: [
                    for (var i = 0; i < day.value.length; i++) ...[
                      if (i > 0) const Divider(indent: 70, endIndent: 16),
                      _EntryTile(
                        entry: day.value[i],
                        min: data.min,
                        max: data.max,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
          ],
        );
      },
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({required this.entry, required this.min, required this.max});

  final _Entry entry;
  final double min;
  final double max;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l;
    final status = StatusColors.of(context);

    final (
      IconData icon,
      Color color,
      String title,
      String? subtitle,
      Color? subtitleColor,
      VoidCallback onTap,
    ) = switch (entry.source) {
      InrLog r => () {
        final band = InrBand.of(r.value, min, max);
        return (
          band.icon,
          band.colorIn(status),
          l.historyInr(fmtInr(r.value), band.label(l)),
          r.notes,
          null,
          () => showInrSheet(context, existing: r),
        );
      }(),
      MedicationLogEntry e => (
        e.log.taken ? Icons.medication_rounded : Icons.warning_amber_rounded,
        e.log.taken ? theme.colorScheme.primary : status.above,
        '${e.medicationName} ${fmtDose(e.log.dosage)}',
        e.log.taken ? l.legendTaken : l.legendMissed,
        e.log.taken ? status.within : status.above,
        () => showDoseLogSheet(context, e),
      ),
      HealthNote n => (
        Icons.sticky_note_2_outlined,
        status.note,
        n.title,
        n.content.isEmpty ? null : n.content,
        null,
        () => showNoteSheet(context, existing: n),
      ),
      _ => throw StateError('Unknown history entry'),
    };

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconTile(
              icon: icon,
              color: color,
              size: 40,
              iconSize: 21,
              radius: 13,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleSmall),
                  if (subtitle != null)
                    Text(
                      subtitle,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color:
                            subtitleColor ?? theme.colorScheme.onSurfaceVariant,
                        fontWeight: subtitleColor != null
                            ? FontWeight.w700
                            : null,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                fmtTime(entry.at),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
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
