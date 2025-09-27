import 'package:flutter/material.dart';
import 'package:heartsafe_inr/widgets/profile_edit_form.dart';
import 'package:heartsafe_inr/widgets/profile_display_view.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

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

  void _saveEdit() {
    setState(() {
      name = _nameController.text;
      mobile = _mobileController.text;
      // INR range is set by sliders
      medication = _medicationController.text;
      doctor = _doctorController.text;
      medTime = _medTimeController.text;
      editing = false;
    });
  }

  void _cancelEdit() {
    setState(() {
      editing = false;
    });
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
                      onCancel: _cancelEdit,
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
