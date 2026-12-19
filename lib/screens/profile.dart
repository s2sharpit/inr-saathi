import 'package:flutter/material.dart';
import 'package:heartsafe_inr/widgets/profile_edit_form.dart';
import 'package:heartsafe_inr/widgets/profile_display_view.dart';
import 'package:heartsafe_inr/data/repositories.dart';
import 'package:heartsafe_inr/utils/input_formatters.dart';
import 'package:heartsafe_inr/l10n/l10n.dart';
import 'package:heartsafe_inr/widgets/glass.dart';

class ProfileScreen extends StatefulWidget {
  final bool forceEdit;
  const ProfileScreen({super.key, this.forceEdit = false});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String name = '';
  String mobile = '';
  RangeValues inrRange = const RangeValues(2.0, 3.0);
  String medication = 'Warfarin';
  String doctor = '';
  String medTime = '18:00';
  bool editing = false;
  bool _loading = true;

  final _nameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _medicationController = TextEditingController();
  final _doctorController = TextEditingController();
  final _medTimeController = TextEditingController();

  void _startEdit() {
    setState(() {
      editing = true;
      _nameController.text = name;
      // Keep only digits and drop a leading 91 country code from older entries.
      var digits = mobile.replaceAll(RegExp(r'\D'), '');
      if (digits.length == 12 && digits.startsWith('91')) {
        digits = digits.substring(2);
      }
      _mobileController.text = digits.length > 10
          ? digits.substring(0, 10)
          : digits;
      // No need to set INR controller, use RangeSlider
      _medicationController.text = medication;
      _doctorController.text = doctor;
      _medTimeController.text = medTime;
    });
  }

  Future<void> _pickMedTime(BuildContext context) async {
    final initialTime = _medTimeController.text.isNotEmpty
        ? TimeOfDay(
            hour: int.tryParse(_medTimeController.text.split(':')[0]) ?? 18,
            minute: int.tryParse(_medTimeController.text.split(':')[1]) ?? 0,
          )
        : const TimeOfDay(hour: 18, minute: 0);
    final picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
    );
    if (picked != null) {
      final formatted =
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      setState(() {
        _medTimeController.text = formatted;
      });
    }
  }

  Future<void> _saveEdit() async {
    final messenger = ScaffoldMessenger.of(context);
    final l = context.l;
    final error = Theme.of(context).colorScheme.error;
    final fields = [
      _nameController,
      _mobileController,
      _medicationController,
      _doctorController,
      _medTimeController,
    ];
    if (fields.any((c) => c.text.trim().isEmpty)) {
      messenger.showSnackBar(
        SnackBar(content: Text(l.fillAllFields), backgroundColor: error),
      );
      return;
    }
    if (!isValidIndianMobile(_mobileController.text.trim())) {
      messenger.showSnackBar(
        SnackBar(content: Text(l.invalidMobile), backgroundColor: error),
      );
      return;
    }
    try {
      await AppData.instance.profile.save(
        name: _nameController.text.trim(),
        phone: _mobileController.text.trim(),
        doctorName: _doctorController.text.trim(),
        medicineName: _medicationController.text.trim(),
        medicineTime: _medTimeController.text.trim(),
        inrMin: inrRange.start,
        inrMax: inrRange.end,
      );
      if (!mounted) return;
      setState(() {
        name = _nameController.text.trim();
        mobile = _mobileController.text.trim();
        medication = _medicationController.text.trim();
        doctor = _doctorController.text.trim();
        medTime = _medTimeController.text.trim();
        editing = false;
      });
      messenger.showSnackBar(SnackBar(content: Text(l.profileSaved)));
      // Close this screen if it was pushed (from Home or Welcome). When it is
      // the app's root (incomplete profile) the app switches to Home by itself.
      final navigator = Navigator.of(context);
      if (navigator.canPop()) navigator.pop();
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(l.couldNotSave('$e')), backgroundColor: error),
      );
    }
  }

  Future<void> _loadProfile() async {
    final p = await AppData.instance.profile.get();
    if (!mounted) return;
    setState(() {
      if (p != null) {
        name = p.name;
        mobile = p.phone;
        inrRange = RangeValues(p.inrMin, p.inrMax);
        if (p.medicineName.isNotEmpty) medication = p.medicineName;
        doctor = p.doctorName;
        if (p.medicineTime.isNotEmpty) medTime = p.medicineTime;
      }
      _loading = false;
      if (widget.forceEdit) _startEdit();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _medicationController.dispose();
    _doctorController.dispose();
    _medTimeController.dispose();
    super.dispose();
  }

  void _cancelEdit() {
    setState(() {
      editing = false;
    });
  }

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  Widget build(BuildContext context) {
    final Widget body;
    if (_loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (editing) {
      body = ProfileEditForm(
        isSetup: widget.forceEdit,
        nameController: _nameController,
        mobileController: _mobileController,
        medicationController: _medicationController,
        doctorController: _doctorController,
        medTimeController: _medTimeController,
        inrRange: inrRange,
        onInrRangeChanged: (values) => setState(() => inrRange = values),
        onSave: _saveEdit,
        onCancel: widget.forceEdit ? null : _cancelEdit,
        onMedTimeTap: () => _pickMedTime(context),
      );
    } else {
      body = ProfileDisplayView(
        name: name,
        mobile: mobile,
        inrRange: inrRange,
        medication: medication,
        doctor: doctor,
        medTime: medTime,
        onEdit: _startEdit,
      );
    }
    final canPop = Navigator.of(context).canPop();
    return GlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          leadingWidth: canPop ? 68 : null,
          leading: canPop
              ? Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: Center(
                    child: DecoratedBox(
                      decoration: glassDecoration(context, radius: 24),
                      child: const BackButton(),
                    ),
                  ),
                )
              : null,
          title: Text(
            widget.forceEdit
                ? context.l.setUpProfile
                : editing
                ? context.l.editProfile
                : context.l.profile,
          ),
        ),
        body: SafeArea(
          top: false,
          child: _loading
              ? body
              : SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                  child: body,
                ),
        ),
      ),
    );
  }
}
