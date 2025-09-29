import 'package:flutter/material.dart';
import 'package:heartsafe_inr/widgets/profile_edit_form.dart';
import 'package:heartsafe_inr/widgets/profile_display_view.dart';
import 'package:heartsafe_inr/services/appwrite_service.dart';

class ProfileScreen extends StatefulWidget {
  final bool forceEdit;
  const ProfileScreen({super.key, this.forceEdit = false});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String name = 'Your Name';
  String mobile = '9876543210';
  RangeValues inrRange = const RangeValues(2.5, 3.5);
  String medication = 'Warfarin';
  String doctor = 'Dr. Smith';
  String medTime = '18:00';
  bool editing = false;

  final _nameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _medicationController = TextEditingController();
  final _doctorController = TextEditingController();
  final _medTimeController = TextEditingController();

  void _startEdit() {
    setState(() {
      editing = true;
      _nameController.text = name;
      _mobileController.text = mobile;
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
      final formatted = picked.hour.toString().padLeft(2, '0') + ':' + picked.minute.toString().padLeft(2, '0');
      setState(() {
        _medTimeController.text = formatted;
      });
    }
  }

  Future<void> _saveEdit() async {
    final userId = await AppwriteService().getUserId();
    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User not found. Please log in again.'), backgroundColor: Colors.red),
      );
      return;
    }
    try {
      await AppwriteService().updateUserProfile(
        userId: userId,
        name: _nameController.text,
        phone: _mobileController.text,
        medicine: _medicationController.text,
        doctor: _doctorController.text,
        medicineTime: _medTimeController.text,
        inrMin: inrRange.start,
        inrMax: inrRange.end,
      );
      setState(() {
        name = _nameController.text;
        mobile = _mobileController.text;
        medication = _medicationController.text;
        doctor = _doctorController.text;
        medTime = _medTimeController.text;
        editing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully!'), backgroundColor: Colors.green),
      );
      // Pop the screen if not in forceEdit mode
      if (!widget.forceEdit && context.mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update profile: $e'), backgroundColor: Colors.red),
      );
    }
  }

  void _cancelEdit() {
    setState(() {
      editing = false;
    });
  }

  @override
  void initState() {
    super.initState();
    if (widget.forceEdit) {
      editing = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: Colors.white,
        foregroundColor: primary,
        elevation: 0,
        automaticallyImplyLeading: !widget.forceEdit,
      ),
      body: Container(
        color: theme.colorScheme.surface.withOpacity(0.04),
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
              child: editing
                  ? ProfileEditForm(
                      nameController: _nameController,
                      mobileController: _mobileController,
                      medicationController: _medicationController,
                      doctorController: _doctorController,
                      medTimeController: _medTimeController,
                      inrRange: inrRange,
                      onInrRangeChanged: (values) {
                        setState(() {
                          inrRange = values;
                        });
                      },
                      onSave: _saveEdit,
                      onCancel: widget.forceEdit ? null : _cancelEdit,
                      onMedTimeTap: () => _pickMedTime(context),
                    )
                  : ProfileDisplayView(
                      name: name,
                      mobile: mobile,
                      inrRange: inrRange,
                      medication: medication,
                      doctor: doctor,
                      medTime: medTime,
                      onEdit: _startEdit,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
