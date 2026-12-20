import 'dart:async';

import 'package:flutter/material.dart';

import '../../data/repositories.dart';
import '../../l10n/l10n.dart';
import '../../logic/ttr.dart';
import '../../theme/app_theme.dart';
import '../../utils/combine.dart';
import '../../utils/format.dart';
import '../../widgets/app_card.dart';
import '../../widgets/entry_sheets.dart';
import '../../widgets/glass.dart';
import '../../widgets/inr_status_card.dart';
import '../../widgets/reminder_widgets.dart';
import '../../widgets/today_doses.dart';
import '../../widgets/week_dose_strip.dart';

/// Show the "your data is only on this phone" card after this much use...
const _backupNudgeAfter = Duration(days: 14);

/// ...and again this long after "Got it".
const _backupNudgeSnooze = Duration(days: 30);

class _TodayData {
  _TodayData(List<Object?> v)
    : profile = v[0] as UserProfile?,
      readings = v[1] as List<InrLog>,
      medications = v[2] as List<Medication>,
      takenToday = v[3] as List<MedicationLog>,
      allLogs = v[4] as List<MedicationLogEntry>,
      onboardingDismissed = v[5] != null,
      backupSnoozedUntil = DateTime.tryParse((v[6] as String?) ?? '');

  final UserProfile? profile;
  final List<InrLog> readings;
  final List<Medication> medications;
  final List<MedicationLog> takenToday;
  final List<MedicationLogEntry> allLogs;
  final bool onboardingDismissed;
  final DateTime? backupSnoozedUntil;
}

/// Tab 1: today's doses first, then INR status, quick actions.
class TodayTab extends StatefulWidget {
  const TodayTab({super.key});

  @override
  State<TodayTab> createState() => _TodayTabState();
}

class _TodayTabState extends State<TodayTab> {
  late Stream<_TodayData> _data;
  late DateTime _now;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _subscribe();
    // Refresh every minute so "overdue" / "missed" stay correct, and start a
    // new day's queries after midnight.
    _ticker = Timer.periodic(const Duration(minutes: 1), (_) {
      final now = DateTime.now();
      final newDay = !sameDay(now, _now);
      setState(() {
        _now = now;
        if (newDay) _subscribe();
      });
    });
  }

  void _subscribe() {
    final d = AppData.instance;
    _data = combineLatest([
      d.profile.watch(),
      d.inr.watch(),
      d.medications.watch(),
      d.medications.watchTakenToday(),
      d.medications.watchLogs(),
      d.settings.watch(SettingsRepository.onboardingDismissed),
      d.settings.watch(SettingsRepository.backupNudgeSnoozedUntil),
    ], _TodayData.new);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l;
    return StreamBuilder<_TodayData>(
      stream: _data,
      builder: (context, snap) {
        final data = snap.data;
        if (data == null) {
          return const Center(child: CircularProgressIndicator());
        }
        final profile = data.profile;
        final readings = data.readings;

        final takenIds = data.takenToday.map((t) => t.medicationId).toSet();
        final allTaken = data.medications.every((m) => takenIds.contains(m.id));

        final min = profile?.inrMin ?? 2.0;
        final max = profile?.inrMax ?? 3.0;
        final since = DateTime(_now.year, _now.month - 3, _now.day);
        final ttr = rosendaalTtr(
          [
            for (final r in readings)
              if (!r.measuredAt.isBefore(since))
                (at: r.measuredAt, value: r.value),
          ],
          min,
          max,
        );

        final doses = [
          SectionTitle(l.todaysDoses),
          TodayDoses(
            medications: data.medications,
            takenToday: data.takenToday,
            profile: profile,
            now: _now,
          ),
        ];
        final inr = [
          const SizedBox(height: 8),
          InrStatusCard(
            latest: readings.isEmpty ? null : readings.first,
            previous: readings.length < 2 ? null : readings[1],
            min: min,
            max: max,
            ttr: ttr,
            onAddReading: () => showInrSheet(context),
          ),
          const SizedBox(height: 12),
        ];

        final hasReading = readings.isNotEmpty;
        final hasDose = data.allLogs.isNotEmpty;
        final showOnboarding =
            !data.onboardingDismissed && !(hasReading && hasDose);

        final createdAt = profile?.createdAt;
        final showBackupNudge =
            createdAt != null &&
            _now.difference(createdAt) > _backupNudgeAfter &&
            (data.backupSnoozedUntil == null ||
                _now.isAfter(data.backupSnoozedUntil!));

        final firstMed = data.medications.isEmpty
            ? null
            : data.medications.first;

        return ListView(
          padding: const EdgeInsets.fromLTRB(
            16,
            4,
            16,
            AppTheme.pageBottomPadding,
          ),
          children: [
            const ReminderBlockCard(),
            if (showOnboarding) ...[
              _OnboardingCard(hasReading: hasReading, hasDose: hasDose),
              const SizedBox(height: 8),
            ],
            // The daily task comes first until it's done (PRD FR-5).
            if (allTaken) ...[...inr, ...doses] else ...[...doses, ...inr],
            if (firstMed != null) ...[
              WeekDoseStrip(
                medication: firstMed,
                logs: [
                  for (final e in data.allLogs)
                    if (e.log.medicationId == firstMed.id) e.log,
                ],
                profile: profile,
                now: _now,
              ),
              const SizedBox(height: 20),
            ],
            const _QuickActions(),
            if (showBackupNudge) ...[
              const SizedBox(height: 20),
              const _BackupNudgeCard(),
            ],
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                l.disclaimerShort,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Pill shortcuts sharing the row: Add INR, Add note.
class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Row(
      children: [
        Expanded(
          child: GlassPillAction(
            icon: Icons.add_chart_rounded,
            label: l.addInr,
            onPressed: () => showInrSheet(context),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: GlassPillAction(
            icon: Icons.edit_note_rounded,
            label: l.addNote,
            onPressed: () => showNoteSheet(context),
          ),
        ),
      ],
    );
  }
}

/// First-days checklist; hides itself once both steps are done.
class _OnboardingCard extends StatelessWidget {
  const _OnboardingCard({required this.hasReading, required this.hasDose});

  final bool hasReading;
  final bool hasDose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(20, 12, 8, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l.gettingStarted,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              IconButton(
                tooltip: l.hide,
                icon: const Icon(Icons.close_rounded),
                onPressed: () => AppData.instance.settings.set(
                  SettingsRepository.onboardingDismissed,
                  DateTime.now().toIso8601String(),
                ),
              ),
            ],
          ),
          _Step(
            done: hasReading,
            label: l.stepAddInr,
            onTap: hasReading ? null : () => showInrSheet(context),
          ),
          _Step(done: hasDose, label: l.stepMarkDose),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.done, required this.label, this.onTap});

  final bool done;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = StatusColors.of(context);
    return Semantics(
      checked: done,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            children: [
              Icon(
                done
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: done ? status.within : theme.colorScheme.outline,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    decoration: done ? TextDecoration.lineThrough : null,
                    color: done ? theme.colorScheme.onSurfaceVariant : null,
                  ),
                ),
              ),
              if (onTap != null)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Icon(
                    Icons.chevron_right_rounded,
                    color: theme.colorScheme.primary,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Reminds the user that their records live only on this phone.
class _BackupNudgeCard extends StatelessWidget {
  const _BackupNudgeCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconTile(
                icon: Icons.cloud_off_outlined,
                color: theme.colorScheme.primary,
                size: 42,
                iconSize: 22,
                radius: 14,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l.backupNudgeTitle,
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            l.backupNudgeBody,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => AppData.instance.settings.set(
                SettingsRepository.backupNudgeSnoozedUntil,
                DateTime.now().add(_backupNudgeSnooze).toIso8601String(),
              ),
              child: Text(l.gotIt),
            ),
          ),
        ],
      ),
    );
  }
}
