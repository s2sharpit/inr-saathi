import 'package:flutter/material.dart';

import '../data/repositories.dart';
import '../l10n/l10n.dart';
import '../utils/format.dart';
import '../utils/input_formatters.dart';
import 'app_card.dart';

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

/// Lets the user pick a past date and time (never in the future).
Future<DateTime?> pickPastDateTime(
  BuildContext context,
  DateTime initial,
) async {
  final now = DateTime.now();
  final date = await showDatePicker(
    context: context,
    initialDate: initial.isAfter(now) ? now : initial,
    firstDate: DateTime(now.year - 5),
    lastDate: now,
  );
  if (date == null || !context.mounted) return null;
  final time = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(initial),
  );
  final picked = DateTime(
    date.year,
    date.month,
    date.day,
    time?.hour ?? initial.hour,
    time?.minute ?? initial.minute,
  );
  return picked.isAfter(now) ? now : picked;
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
            Text(title, style: Theme.of(context).textTheme.titleLarge),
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
  } catch (e) {
    onError();
    messenger.showSnackBar(SnackBar(content: Text(l.couldNotSave('$e'))));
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
  late DateTime _measuredAt = widget.existing?.measuredAt ?? DateTime.now();
  String? _error;
  bool _busy = false;

  bool get _editing => widget.existing != null;

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await pickPastDateTime(context, _measuredAt);
    if (picked != null && mounted) setState(() => _measuredAt = picked);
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
    await _saveAndClose(
      context,
      () => _editing
          ? repo.update(
              widget.existing!.id,
              value: value,
              measuredAt: _measuredAt,
            )
          : repo.add(value, measuredAt: _measuredAt),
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

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return _SheetScaffold(
      title: _editing ? l.editInrTitle : l.addInrTitle,
      children: [
        TextField(
          controller: _value,
          autofocus: !_editing,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: inrValueFormatters,
          textInputAction: TextInputAction.done,
          style: Theme.of(context).textTheme.headlineSmall,
          decoration: InputDecoration(
            labelText: l.inrValueLabel,
            hintText: l.inrValueHint,
            errorText: _error,
          ),
          onChanged: (_) {
            if (_error != null) setState(() => _error = null);
          },
          onSubmitted: (_) => _save(),
        ),
        const SizedBox(height: 12),
        PickerField(
          icon: Icons.event_outlined,
          label: l.measuredLabel,
          value: fmtDateTime(_measuredAt),
          onTap: _pickDate,
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: _busy ? null : _save,
          child: Text(_editing ? l.saveChanges : l.saveReading),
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

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return _SheetScaffold(
      title: _editing ? l.editNoteTitle : l.addNoteTitle,
      children: [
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
        const SizedBox(height: 24),
        FilledButton(
          onPressed: _busy ? null : _save,
          child: Text(_editing ? l.saveChanges : l.saveNote),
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

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final options = {
      ...MedicationRepository.dosagesOf(widget.entry.medication),
      widget.entry.log.dosage,
    }.toList()..sort();
    return _SheetScaffold(
      title: l.editDoseTitle(widget.entry.medicationName),
      children: [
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
          ],
        ),
        const SizedBox(height: 16),
        PickerField(
          icon: Icons.schedule_outlined,
          label: l.takenAtLabel,
          value: fmtDateTime(_at),
          onTap: () async {
            final picked = await pickPastDateTime(context, _at);
            if (picked != null && mounted) setState(() => _at = picked);
          },
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: _busy ? null : _save,
          child: Text(l.saveChanges),
        ),
        const SizedBox(height: 8),
        _DeleteButton(label: l.deleteDose, onPressed: _busy ? null : _delete),
      ],
    );
  }
}
