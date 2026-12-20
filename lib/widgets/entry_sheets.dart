import 'package:flutter/material.dart';

import '../data/repositories.dart';
import '../l10n/l10n.dart';
import '../theme/inr_band.dart';
import '../utils/format.dart';
import '../logic/dose_parse.dart';
import '../logic/edit_lock.dart';
import '../utils/input_formatters.dart';
import 'app_card.dart';
import 'glass.dart';
import 'inr_status_card.dart' show RangeGauge;

Future<void> _sheet(BuildContext context, Widget child) => showModalBottomSheet(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => child,
);

/// Add a new INR reading, or edit/delete [existing].
Future<void> showInrSheet(BuildContext context, {InrLog? existing}) =>
    _sheet(context, _InrSheet(existing: existing));

/// Add a new note, or edit/delete [existing].
Future<void> showNoteSheet(BuildContext context, {HealthNote? existing}) =>
    _sheet(context, _NoteSheet(existing: existing));

/// Edit or delete a recorded dose.
Future<void> showDoseLogSheet(BuildContext context, MedicationLogEntry entry) =>
    _sheet(context, _DoseLogSheet(entry: entry));

/// Add or remove a medication's dose options.
Future<void> showDoseOptionsSheet(BuildContext context, Medication m) =>
    _sheet(context, _DoseOptionsSheet(medication: m));

/// Asks for a dose not in the options. Returns the dose and whether to add
/// it to the options, or null if cancelled.
Future<({double mg, bool save})?> showOtherDoseDialog(BuildContext context) =>
    showDialog(context: context, builder: (_) => const _OtherDoseDialog());

/// Picks a dose with [showOtherDoseDialog], saving it to [m]'s options if
/// asked. Returns the dose, or null if cancelled.
Future<double?> pickOtherDose(BuildContext context, Medication m) async {
  final r = await showOtherDoseDialog(context);
  if (r == null) return null;
  if (r.save) await AppData.instance.medications.addDosage(m, r.mg);
  return r.mg;
}

/// "+ Other dose" chip shown after the dose options.
class OtherDoseChip extends StatelessWidget {
  const OtherDoseChip({super.key, required this.onPressed});
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => ActionChip(
    avatar: const Icon(Icons.add_rounded, size: 18),
    label: Text(context.l.otherDose),
    onPressed: onPressed,
  );
}

/// Changes only the date of [current] (never into the future).
Future<DateTime?> pickPastDate(BuildContext context, DateTime current) async {
  final now = DateTime.now();
  final date = await showDatePicker(
    context: context,
    initialDate: current.isAfter(now) ? now : current,
    firstDate: DateTime(now.year - 5),
    lastDate: now,
  );
  if (date == null) return null;
  final picked = DateTime(
    date.year,
    date.month,
    date.day,
    current.hour,
    current.minute,
  );
  return picked.isAfter(now) ? now : picked;
}

/// Changes only the time of [current] (never into the future).
Future<DateTime?> pickPastTime(BuildContext context, DateTime current) async {
  final time = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(current),
  );
  if (time == null) return null;
  final picked = DateTime(
    current.year,
    current.month,
    current.day,
    time.hour,
    time.minute,
  );
  final now = DateTime.now();
  return picked.isAfter(now) ? now : picked;
}

/// Date and time as two tiles side by side (stacked with very large text).
class _DateTimeFields extends StatelessWidget {
  const _DateTimeFields({
    required this.value,
    required this.onChanged,
    required this.dateLabel,
  });

  final DateTime value;
  final ValueChanged<DateTime> onChanged;
  final String dateLabel;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final date = PickerField(
      icon: Icons.event_outlined,
      label: dateLabel,
      value: fmtDate(value),
      onTap: () async {
        final p = await pickPastDate(context, value);
        if (p != null) onChanged(p);
      },
    );
    final time = PickerField(
      icon: Icons.schedule_outlined,
      label: l.timeLabel,
      value: fmtTime(value),
      onTap: () async {
        final p = await pickPastTime(context, value);
        if (p != null) onChanged(p);
      },
    );
    if (MediaQuery.textScalerOf(context).scale(16) > 22) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [date, const SizedBox(height: 10), time],
      );
    }
    return Row(
      children: [
        Expanded(child: date),
        const SizedBox(width: 10),
        Expanded(child: time),
      ],
    );
  }
}

class _SheetScaffold extends StatelessWidget {
  const _SheetScaffold({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 20),
            ...children,
          ],
        ),
      ),
    );
  }
}

/// Runs [action], closes the sheet and shows [message]; shows the error
/// instead if it fails.
Future<void> _saveAndClose(
  BuildContext context,
  Future<void> Function() action,
  String message,
  VoidCallback onError,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);
  final l = context.l;
  try {
    await action();
    navigator.pop();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  } on EntryLockedException {
    // The sheet was open while the edit window ran out.
    navigator.pop();
    messenger.showSnackBar(SnackBar(content: Text(l.entryNowLocked)));
  } catch (e) {
    onError();
    messenger.showSnackBar(SnackBar(content: Text(l.couldNotSave('$e'))));
  }
}

/// "You can change this until …" under an editable entry's title.
class _EditableUntil extends StatelessWidget {
  const _EditableUntil(this.createdAt);
  final DateTime createdAt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        context.l.editableUntil(fmtDateTime(editableUntil(createdAt))),
        textAlign: TextAlign.center,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// Read-only view of an entry saved more than [editWindow] ago.
class _LockedSheet extends StatelessWidget {
  const _LockedSheet({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return _SheetScaffold(
      title: title,
      children: [
        ...children,
        const SizedBox(height: 16),
        InlineNotice(icon: Icons.lock_outline, text: l.entryLockedNotice),
        const SizedBox(height: 16),
        FilledButton.tonal(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.close),
        ),
      ],
    );
  }
}

/// One labelled value in a [_LockedSheet].
class _ReadOnlyField extends StatelessWidget {
  const _ReadOnlyField({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: theme.colorScheme.onSurfaceVariant),
      title: Text(
        label,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      subtitle: Text(value, style: theme.textTheme.bodyLarge),
    );
  }
}

class _DeleteButton extends StatelessWidget {
  const _DeleteButton({required this.label, required this.onPressed});
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final error = Theme.of(context).colorScheme.error;
    return TextButton.icon(
      onPressed: onPressed,
      style: TextButton.styleFrom(foregroundColor: error),
      icon: const Icon(Icons.delete_outline),
      label: Text(label),
    );
  }
}

// ---------------------------------------------------------------- INR

class _InrSheet extends StatefulWidget {
  const _InrSheet({this.existing});
  final InrLog? existing;

  @override
  State<_InrSheet> createState() => _InrSheetState();
}

class _InrSheetState extends State<_InrSheet> {
  late final _value = TextEditingController(
    text: widget.existing == null ? '' : fmtInr(widget.existing!.value),
  );
  late final _note = TextEditingController(text: widget.existing?.notes ?? '');
  late DateTime _measuredAt = widget.existing?.measuredAt ?? DateTime.now();
  late final Stream<UserProfile?> _profile = AppData.instance.profile.watch();
  String? _error;
  bool _busy = false;

  bool get _editing => widget.existing != null;

  @override
  void dispose() {
    _value.dispose();
    _note.dispose();
    super.dispose();
  }

  double? get _typed {
    final v = double.tryParse(_value.text.trim().replaceAll(',', '.'));
    return v == null || v < 0.5 || v > 10 ? null : v;
  }

  Future<bool> _confirmUnusual(double v) async {
    final l = context.l;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.areYouSure),
        content: Text(l.unusualInr(fmtInr(v))),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l.checkAgain),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l.saveAnyway),
          ),
        ],
      ),
    );
    return ok == true;
  }

  Future<void> _save() async {
    final l = context.l;
    final parsed = double.tryParse(_value.text.trim().replaceAll(',', '.'));
    if (parsed == null || parsed < 0.5 || parsed > 10.0) {
      setState(() => _error = l.inrValueError);
      return;
    }
    final value = (parsed * 10).round() / 10;
    if ((value < 1.5 || value > 4.5) && !await _confirmUnusual(value)) return;
    if (!mounted) return;

    setState(() => _busy = true);
    final repo = AppData.instance.inr;
    final note = _note.text.trim().isEmpty ? null : _note.text.trim();
    await _saveAndClose(
      context,
      () => _editing
          ? repo.update(
              widget.existing!.id,
              value: value,
              measuredAt: _measuredAt,
              notes: note,
            )
          : repo.add(value, measuredAt: _measuredAt, notes: note),
      _editing ? l.readingUpdated : l.inrSaved(fmtInr(value)),
      () => mounted ? setState(() => _busy = false) : null,
    );
  }

  Future<void> _delete() async {
    final l = context.l;
    if (!await confirmDelete(
      context,
      title: l.deleteReadingTitle,
      message: l.deleteReadingMessage,
    )) {
      return;
    }
    if (!mounted) return;
    setState(() => _busy = true);
    await _saveAndClose(
      context,
      () => AppData.instance.inr.delete(widget.existing!.id),
      l.readingDeleted,
      () => mounted ? setState(() => _busy = false) : null,
    );
  }

  /// Decided once, when the sheet opens.
  late final bool _locked =
      _editing && isLocked(widget.existing!.createdAt, DateTime.now());

  Widget _buildLocked(BuildContext context) {
    final l = context.l;
    final theme = Theme.of(context);
    final r = widget.existing!;
    return _LockedSheet(
      title: l.viewInrTitle,
      children: [
        Text(
          fmtInr(r.value),
          textAlign: TextAlign.center,
          style: theme.textTheme.displayMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        StreamBuilder<UserProfile?>(
          stream: _profile,
          builder: (context, snap) => Center(
            child: StatusPill(
              InrBand.of(
                r.value,
                snap.data?.inrMin ?? 2.0,
                snap.data?.inrMax ?? 3.0,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        _ReadOnlyField(
          icon: Icons.event_outlined,
          label: l.measuredLabel,
          value: fmtDateTime(r.measuredAt),
        ),
        if ((r.notes ?? '').isNotEmpty)
          _ReadOnlyField(
            icon: Icons.notes_outlined,
            label: l.inrNoteLabel,
            value: r.notes!,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_locked) return _buildLocked(context);
    final l = context.l;
    final theme = Theme.of(context);
    return _SheetScaffold(
      title: _editing ? l.editInrTitle : l.addInrTitle,
      children: [
        if (_editing) _EditableUntil(widget.existing!.createdAt),
        TextField(
          controller: _value,
          autofocus: !_editing,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: inrValueFormatters,
          textInputAction: TextInputAction.done,
          textAlign: TextAlign.center,
          style: theme.textTheme.displayMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
          decoration: InputDecoration(
            labelText: l.inrValueLabel,
            floatingLabelAlignment: FloatingLabelAlignment.center,
            hintText: l.inrValueHint,
            errorText: _error,
          ),
          onChanged: (_) => setState(() => _error = null),
          onSubmitted: (_) => _save(),
        ),
        const SizedBox(height: 14),
        // Live status against the user's target range.
        StreamBuilder<UserProfile?>(
          stream: _profile,
          builder: (context, snap) {
            final min = snap.data?.inrMin ?? 2.0;
            final max = snap.data?.inrMax ?? 3.0;
            final v = _typed;
            return AnimatedSize(
              duration: const Duration(milliseconds: 200),
              child: v == null
                  ? Text(
                      l.yourTargetRange(fmtInr(min), fmtInr(max)),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    )
                  : Column(
                      children: [
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            StatusPill(InrBand.of(v, min, max)),
                            Text(
                              l.targetShort(fmtInr(min), fmtInr(max)),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        RangeGauge(value: v, min: min, max: max),
                      ],
                    ),
            );
          },
        ),
        const SizedBox(height: 18),
        _DateTimeFields(
          value: _measuredAt,
          dateLabel: l.measuredLabel,
          onChanged: (d) => setState(() => _measuredAt = d),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _note,
          textCapitalization: TextCapitalization.sentences,
          minLines: 2,
          maxLines: 4,
          decoration: InputDecoration(
            labelText: l.inrNoteLabel,
            hintText: l.inrNoteHint,
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: 22),
        GradientButton(
          onPressed: _busy ? null : _save,
          label: Text(_editing ? l.saveChanges : l.saveReading),
        ),
        if (_editing) ...[
          const SizedBox(height: 8),
          _DeleteButton(
            label: l.deleteReading,
            onPressed: _busy ? null : _delete,
          ),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------- Notes

class _NoteSheet extends StatefulWidget {
  const _NoteSheet({this.existing});
  final HealthNote? existing;

  @override
  State<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<_NoteSheet> {
  late final _title = TextEditingController(text: widget.existing?.title ?? '');
  late final _body = TextEditingController(
    text: widget.existing?.content ?? '',
  );
  String? _error;
  bool _busy = false;

  bool get _editing => widget.existing != null;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = context.l;
    final title = _title.text.trim();
    if (title.isEmpty) {
      setState(() => _error = l.noteTitleError);
      return;
    }
    setState(() => _busy = true);
    final repo = AppData.instance.notes;
    final body = _body.text.trim();
    await _saveAndClose(
      context,
      () => _editing
          ? repo.update(widget.existing!.id, title: title, content: body)
          : repo.add(title: title, content: body),
      _editing ? l.noteUpdated : l.noteSaved,
      () => mounted ? setState(() => _busy = false) : null,
    );
  }

  Future<void> _delete() async {
    final l = context.l;
    if (!await confirmDelete(
      context,
      title: l.deleteNoteTitle,
      message: l.deleteNoteMessage,
    )) {
      return;
    }
    if (!mounted) return;
    setState(() => _busy = true);
    await _saveAndClose(
      context,
      () => AppData.instance.notes.delete(widget.existing!.id),
      l.noteDeleted,
      () => mounted ? setState(() => _busy = false) : null,
    );
  }

  /// Decided once, when the sheet opens.
  late final bool _locked =
      _editing && isLocked(widget.existing!.createdAt, DateTime.now());

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    if (_locked) {
      final n = widget.existing!;
      return _LockedSheet(
        title: l.viewNoteTitle,
        children: [
          _ReadOnlyField(
            icon: Icons.title_outlined,
            label: l.noteTitleLabel,
            value: n.title,
          ),
          if (n.content.isNotEmpty)
            _ReadOnlyField(
              icon: Icons.notes_outlined,
              label: l.noteBodyLabel,
              value: n.content,
            ),
          _ReadOnlyField(
            icon: Icons.event_outlined,
            label: l.savedOnLabel,
            value: fmtDateTime(n.createdAt),
          ),
        ],
      );
    }
    return _SheetScaffold(
      title: _editing ? l.editNoteTitle : l.addNoteTitle,
      children: [
        if (_editing) _EditableUntil(widget.existing!.createdAt),
        TextField(
          controller: _title,
          autofocus: !_editing,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: l.noteTitleLabel,
            hintText: l.noteTitleHint,
            errorText: _error,
          ),
          onChanged: (_) {
            if (_error != null) setState(() => _error = null);
          },
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _body,
          textCapitalization: TextCapitalization.sentences,
          minLines: 3,
          maxLines: 6,
          decoration: InputDecoration(
            labelText: l.noteBodyLabel,
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: 22),
        GradientButton(
          onPressed: _busy ? null : _save,
          label: Text(_editing ? l.saveChanges : l.saveNote),
        ),
        if (_editing) ...[
          const SizedBox(height: 8),
          _DeleteButton(label: l.deleteNote, onPressed: _busy ? null : _delete),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------- Doses

class _DoseLogSheet extends StatefulWidget {
  const _DoseLogSheet({required this.entry});
  final MedicationLogEntry entry;

  @override
  State<_DoseLogSheet> createState() => _DoseLogSheetState();
}

class _DoseLogSheetState extends State<_DoseLogSheet> {
  late double _dose = widget.entry.log.dosage;
  late DateTime _at = widget.entry.log.intakeDate;
  bool _busy = false;

  Future<void> _save() async {
    final l = context.l;
    setState(() => _busy = true);
    await _saveAndClose(
      context,
      () => AppData.instance.medications.updateLog(
        widget.entry.log.id,
        dosage: _dose,
        intakeDate: _at,
      ),
      l.doseUpdated,
      () => mounted ? setState(() => _busy = false) : null,
    );
  }

  Future<void> _delete() async {
    final l = context.l;
    if (!await confirmDelete(
      context,
      title: l.deleteDoseTitle,
      message: l.deleteDoseMessage,
    )) {
      return;
    }
    if (!mounted) return;
    setState(() => _busy = true);
    await _saveAndClose(
      context,
      () => AppData.instance.medications.deleteLog(widget.entry.log.id),
      l.doseDeleted,
      () => mounted ? setState(() => _busy = false) : null,
    );
  }

  /// Decided once, when the sheet opens.
  late final bool _locked = isLocked(
    widget.entry.log.createdAt,
    DateTime.now(),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final log = widget.entry.log;
    if (_locked) {
      return _LockedSheet(
        title: l.viewDoseTitle(widget.entry.medicationName),
        children: [
          _ReadOnlyField(
            icon: Icons.medication_outlined,
            label: l.doseLabel,
            value: fmtDose(log.dosage),
          ),
          _ReadOnlyField(
            icon: Icons.schedule_outlined,
            label: l.takenAtLabel,
            value: fmtDateTime(log.intakeDate),
          ),
        ],
      );
    }
    final options = {
      ...MedicationRepository.dosagesOf(widget.entry.medication),
      log.dosage,
      _dose,
    }.toList()..sort();
    return _SheetScaffold(
      title: l.editDoseTitle(widget.entry.medicationName),
      children: [
        _EditableUntil(log.createdAt),
        Text(l.doseLabel, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final mg in options)
              ChoiceChip(
                label: Text(fmtDose(mg)),
                selected: _dose == mg,
                onSelected: (_) => setState(() => _dose = mg),
              ),
            OtherDoseChip(
              onPressed: _busy
                  ? null
                  : () async {
                      final mg = await pickOtherDose(
                        context,
                        widget.entry.medication,
                      );
                      if (mg != null && mounted) setState(() => _dose = mg);
                    },
            ),
          ],
        ),
        const SizedBox(height: 16),
        _DateTimeFields(
          value: _at,
          dateLabel: l.takenAtLabel,
          onChanged: (d) => setState(() => _at = d),
        ),
        const SizedBox(height: 22),
        GradientButton(
          onPressed: _busy ? null : _save,
          label: Text(l.saveChanges),
        ),
        const SizedBox(height: 8),
        _DeleteButton(label: l.deleteDose, onPressed: _busy ? null : _delete),
      ],
    );
  }
}

// ---------------------------------------------------------- Dose options

class _OtherDoseDialog extends StatefulWidget {
  const _OtherDoseDialog();

  @override
  State<_OtherDoseDialog> createState() => _OtherDoseDialogState();
}

class _OtherDoseDialogState extends State<_OtherDoseDialog> {
  final _controller = TextEditingController();
  bool _save = true;
  bool _showError = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final mg = parseDose(_controller.text);
    if (mg == null) {
      setState(() => _showError = true);
      return;
    }
    Navigator.of(context).pop((mg: mg, save: _save));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return AlertDialog(
      title: Text(l.enterDoseTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _controller,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: doseFormatters,
            textInputAction: TextInputAction.done,
            onChanged: (_) {
              if (_showError) setState(() => _showError = false);
            },
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: l.doseMgLabel,
              suffixText: 'mg',
              errorText: _showError ? l.doseInvalid : null,
              errorMaxLines: 2,
            ),
          ),
          const SizedBox(height: 8),
          CheckboxListTile(
            value: _save,
            onChanged: (v) => setState(() => _save = v ?? false),
            title: Text(l.addToDoseOptions),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l.useDose)),
      ],
    );
  }
}

class _DoseOptionsSheet extends StatefulWidget {
  const _DoseOptionsSheet({required this.medication});
  final Medication medication;

  @override
  State<_DoseOptionsSheet> createState() => _DoseOptionsSheetState();
}

class _DoseOptionsSheetState extends State<_DoseOptionsSheet> {
  late final List<double> _doses = MedicationRepository.dosagesOf(
    widget.medication,
  )..sort();
  final _controller = TextEditingController();
  bool _showError = false;
  bool _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _add() {
    final mg = parseDose(_controller.text);
    if (mg == null) {
      setState(() => _showError = true);
      return;
    }
    setState(() {
      if (!_doses.contains(mg)) {
        _doses
          ..add(mg)
          ..sort();
      }
      _controller.clear();
      _showError = false;
    });
  }

  Future<void> _save() async {
    final l = context.l;
    setState(() => _busy = true);
    await _saveAndClose(
      context,
      () =>
          AppData.instance.medications.setDosages(widget.medication.id, _doses),
      l.doseOptionsSaved,
      () => mounted ? setState(() => _busy = false) : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l;
    final canRemove = _doses.length > 1;
    return _SheetScaffold(
      title: l.editDoseOptionsTitle,
      children: [
        Text(
          l.doseOptionsHelp,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final mg in _doses)
              InputChip(
                label: Text(fmtDose(mg)),
                onDeleted: canRemove
                    ? () => setState(() => _doses.remove(mg))
                    : null,
                deleteButtonTooltipMessage: l.removeDose(fmtDose(mg)),
              ),
          ],
        ),
        if (!canRemove) ...[
          const SizedBox(height: 6),
          Text(
            l.keepOneDose,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: doseFormatters,
                textInputAction: TextInputAction.done,
                onChanged: (_) {
                  if (_showError) setState(() => _showError = false);
                },
                onSubmitted: (_) => _add(),
                decoration: InputDecoration(
                  labelText: l.doseMgLabel,
                  suffixText: 'mg',
                  errorText: _showError ? l.doseInvalid : null,
                  errorMaxLines: 2,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: FilledButton.tonalIcon(
                onPressed: _add,
                style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
                icon: const Icon(Icons.add_rounded),
                label: Text(l.addDose),
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        GradientButton(
          onPressed: _busy ? null : _save,
          label: Text(l.saveChanges),
        ),
      ],
    );
  }
}
