import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/repositories.dart';
import '../l10n/l10n.dart';
import '../logic/dose_status.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import 'app_card.dart';
import 'entry_sheets.dart';
import 'glass.dart';

/// The profile's dose time applies to the profile's medicine.
/// Returns today's scheduled date-time for [med], or null.
DateTime? scheduledFor(Medication med, UserProfile? profile, DateTime now) {
  if (profile == null || profile.medicineTime.isEmpty) return null;
  if (profile.medicineName.trim().toLowerCase() !=
      med.name.trim().toLowerCase()) {
    return null;
  }
  return scheduledToday(profile.medicineTime, now);
}

/// Today's doses (PRD FR-5): one-tap "Taken" with the usual dose pre-filled,
/// overdue / missed states, and Undo. Status comes from saved logs.
class TodayDoses extends StatelessWidget {
  const TodayDoses({
    super.key,
    required this.medications,
    required this.takenToday,
    required this.profile,
    required this.now,
  });

  final List<Medication> medications;
  final List<MedicationLog> takenToday;
  final UserProfile? profile;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    if (medications.isEmpty) {
      return AppCard(
        child: EmptyState(
          icon: Icons.medication_outlined,
          title: l.noMedicinesTitle,
          message: l.noMedicinesMessage,
        ),
      );
    }
    return Column(
      children: [
        for (final med in medications) ...[
          _DoseCard(
            key: ValueKey(med.id),
            medication: med,
            takenLog: _latest(
              takenToday.where((log) => log.medicationId == med.id),
            ),
            scheduled: scheduledFor(med, profile, now),
            now: now,
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  static MedicationLog? _latest(Iterable<MedicationLog> logs) => logs.isEmpty
      ? null
      : logs.reduce((a, b) => a.intakeDate.isAfter(b.intakeDate) ? a : b);
}

class _DoseCard extends StatefulWidget {
  const _DoseCard({
    super.key,
    required this.medication,
    required this.takenLog,
    required this.scheduled,
    required this.now,
  });

  final Medication medication;
  final MedicationLog? takenLog;
  final DateTime? scheduled;
  final DateTime now;

  @override
  State<_DoseCard> createState() => _DoseCardState();
}

class _DoseCardState extends State<_DoseCard> {
  /// The dose the user usually takes (last one logged), shown as one tap.
  double? _usual;
  bool _loadedUsual = false;

  /// True when the user tapped "Different dose?" (or there's no usual dose).
  bool _choosing = false;
  double? _chosen;
  bool _saving = false;

  List<double> get _options =>
      MedicationRepository.dosagesOf(widget.medication);

  @override
  void initState() {
    super.initState();
    _loadUsual();
  }

  @override
  void didUpdateWidget(_DoseCard old) {
    super.didUpdateWidget(old);
    // After an Undo the card is back to "not taken": refresh the usual dose.
    if (old.takenLog != null && widget.takenLog == null) _loadUsual();
  }

  Future<void> _loadUsual() async {
    final last = await AppData.instance.medications.lastDose(
      widget.medication.id,
    );
    if (!mounted) return;
    setState(() {
      _usual = last ?? (_options.length == 1 ? _options.first : null);
      _loadedUsual = true;
      _choosing = false;
      _chosen = null;
    });
  }

  Future<void> _markTaken(double dose) async {
    final l = context.l;
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    final repo = AppData.instance.medications;
    try {
      final id = await repo.logIntake(
        medicationId: widget.medication.id,
        dosage: dose,
        taken: true,
      );
      HapticFeedback.mediumImpact();
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 6),
          // A snackbar with an action stays until tapped unless told not to.
          persist: false,
          content: Text(
            l.doseMarkedTaken(widget.medication.name, fmtDose(dose)),
          ),
          action: SnackBarAction(
            label: l.undo,
            onPressed: () => repo.deleteLog(id),
          ),
        ),
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l.couldNotSave('$e'))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _openTakenLog() async {
    final log = widget.takenLog;
    if (log == null) return;
    await showDoseLogSheet(context, MedicationLogEntry(log, widget.medication));
  }

  @override
  Widget build(BuildContext context) {
    final state = doseState(
      takenToday: widget.takenLog != null,
      scheduled: widget.scheduled,
      now: widget.now,
    );
    // Animate between "to do" and "taken".
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      switchInCurve: Curves.easeOutBack,
      transitionBuilder: (child, anim) => FadeTransition(
        opacity: anim,
        child: ScaleTransition(
          scale: Tween(begin: 0.96, end: 1.0).animate(anim),
          child: child,
        ),
      ),
      child: state == DoseState.taken
          ? KeyedSubtree(
              key: const ValueKey('taken'),
              child: _buildTaken(context),
            )
          : KeyedSubtree(
              key: const ValueKey('todo'),
              child: _buildTodo(context, state),
            ),
    );
  }

  Widget _icon(
    BuildContext context, {
    required IconData icon,
    required Color bg,
    required Color fg,
  }) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(icon, color: fg),
    );
  }

  Widget _buildTaken(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l;
    final status = StatusColors.of(context);
    final log = widget.takenLog!;
    return AppCard(
      onTap: _openTakenLog,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.5, end: 1),
            duration: const Duration(milliseconds: 450),
            curve: Curves.elasticOut,
            builder: (context, s, child) =>
                Transform.scale(scale: s, child: child),
            child: _icon(
              context,
              icon: Icons.check_rounded,
              bg: status.within.withValues(alpha: 0.15),
              fg: status.within,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.medication.name,
                  style: theme.textTheme.titleMedium,
                ),
                Text(
                  l.takenDoseAt(fmtDose(log.dosage), fmtTime(log.intakeDate)),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: status.within,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.edit_outlined,
            color: theme.colorScheme.onSurfaceVariant,
            semanticLabel: l.edit,
          ),
        ],
      ),
    );
  }

  Widget _buildTodo(BuildContext context, DoseState state) {
    final theme = Theme.of(context);
    final l = context.l;
    final status = StatusColors.of(context);
    final scheduled = widget.scheduled;

    final (Color? accent, String subtitle, IconData icon) = switch (state) {
      DoseState.overdue => (
        status.below,
        l.doseOverdue(fmtDuration(l, widget.now.difference(scheduled!))),
        Icons.schedule_rounded,
      ),
      DoseState.missed => (
        status.above,
        l.doseMissed(fmtTime(scheduled!)),
        Icons.warning_amber_rounded,
      ),
      _ => (
        null,
        scheduled != null ? l.doseDueAt(fmtTime(scheduled)) : l.doseNotTakenYet,
        Icons.medication_rounded,
      ),
    };

    final usual = _usual;
    final oneTap = _loadedUsual && usual != null && !_choosing;

    return AppCard(
      borderColor: accent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (accent == null)
                IconTile(icon: icon)
              else
                _icon(
                  context,
                  icon: icon,
                  bg: accent.withValues(alpha: 0.12),
                  fg: accent,
                ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.medication.name,
                      style: theme.textTheme.titleMedium,
                    ),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: accent ?? theme.colorScheme.onSurfaceVariant,
                        fontWeight: accent != null ? FontWeight.w600 : null,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (!_loadedUsual)
            const SizedBox(height: 56)
          else if (oneTap) ...[
            GradientButton(
              onPressed: _saving ? null : () => _markTaken(usual),
              icon: const Icon(Icons.check_rounded, size: 24),
              label: Text(l.takenButton(fmtDose(usual))),
            ),
            const SizedBox(height: 4),
            TextButton(
              onPressed: () => setState(() => _choosing = true),
              child: Text(l.differentDose),
            ),
          ] else ...[
            Text(l.chooseTodaysDose, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final mg in {..._options, ?_chosen}.toList()..sort())
                  ChoiceChip(
                    label: Text(fmtDose(mg)),
                    selected: _chosen == mg,
                    onSelected: (sel) =>
                        setState(() => _chosen = sel ? mg : null),
                  ),
                OtherDoseChip(
                  onPressed: _saving
                      ? null
                      : () async {
                          final mg = await pickOtherDose(
                            context,
                            widget.medication,
                          );
                          if (mg != null && mounted) {
                            setState(() => _chosen = mg);
                          }
                        },
                ),
              ],
            ),
            const SizedBox(height: 16),
            GradientButton(
              onPressed: _chosen == null || _saving
                  ? null
                  : () => _markTaken(_chosen!),
              icon: const Icon(Icons.check_rounded),
              label: Text(
                _chosen == null
                    ? l.chooseADose
                    : l.markDoseTaken(fmtDose(_chosen!)),
              ),
            ),
            if (usual != null) ...[
              const SizedBox(height: 4),
              TextButton(
                onPressed: () => setState(() {
                  _choosing = false;
                  _chosen = null;
                }),
                child: Text(l.cancel),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
