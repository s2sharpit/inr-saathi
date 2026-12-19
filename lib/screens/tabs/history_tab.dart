import 'package:flutter/material.dart';

import '../../data/repositories.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../../theme/inr_band.dart';
import '../../utils/combine.dart';
import '../../utils/format.dart';
import '../../widgets/app_card.dart';
import '../../widgets/entry_sheets.dart';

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

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final f in _Filter.values)
                  ChoiceChip(
                    label: Text(f.label(l)),
                    selected: _filter == f,
                    onSelected: (_) => setState(() => _filter = f),
                  ),
              ],
            ),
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
              Card(
                child: Column(
                  children: [
                    for (var i = 0; i < day.value.length; i++) ...[
                      if (i > 0) const Divider(indent: 72),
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
      VoidCallback onTap,
    ) = switch (entry.source) {
      InrLog r => () {
        final band = InrBand.of(r.value, min, max);
        return (
          band.icon,
          band.colorIn(status),
          l.historyInr(fmtInr(r.value), band.label(l)),
          r.notes,
          () => showInrSheet(context, existing: r),
        );
      }(),
      MedicationLogEntry e => (
        e.log.taken ? Icons.medication_rounded : Icons.warning_amber_rounded,
        e.log.taken ? theme.colorScheme.primary : status.above,
        e.log.taken
            ? l.historyDoseTaken(e.medicationName, fmtDose(e.log.dosage))
            : l.historyDoseMissed(e.medicationName, fmtDose(e.log.dosage)),
        null,
        () => showDoseLogSheet(context, e),
      ),
      HealthNote n => (
        Icons.sticky_note_2_outlined,
        status.note,
        n.title,
        n.content.isEmpty ? null : n.content,
        () => showNoteSheet(context, existing: n),
      ),
      _ => throw StateError('Unknown history entry'),
    };

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
      leading: CircleAvatar(
        radius: 22,
        backgroundColor: color.withValues(alpha: 0.12),
        child: Icon(icon, color: color),
      ),
      title: Text(
        title,
        style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        [fmtTime(entry.at), ?subtitle].join(' · '),
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      trailing: Icon(Icons.chevron_right_rounded, semanticLabel: l.edit),
    );
  }
}
