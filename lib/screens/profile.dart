import 'package:flutter/material.dart';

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
  final _inrController = TextEditingController();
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Profile info card
                  Text('Account', style: theme.textTheme.titleLarge?.copyWith(color: primary, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                   Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: primary.withOpacity(0.13),
                          width: 1.0,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 32),
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 60,
                              backgroundColor: primary.withOpacity(0.12),
                              child: Icon(Icons.person, size: 60, color: primary),
                            ),
                            const SizedBox(height: 24),
                            editing
                                ? Column(
                                    children: [
                                      TextField(
                                        controller: _nameController,
                                        decoration: InputDecoration(labelText: 'Name', prefixIcon: Icon(Icons.person, color: primary)),
                                      ),
                                      const SizedBox(height: 12),
                                      TextField(
                                        controller: _mobileController,
                                        decoration: InputDecoration(labelText: 'Mobile Number', prefixIcon: Icon(Icons.phone, color: primary)),
                                        keyboardType: TextInputType.phone,
                                      ),
                                    ],
                                  )
                                : Column(
                                    children: [
                                      Text(
                                        name,
                                        style: theme.textTheme.headlineMedium?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: primary,
                                          letterSpacing: 1.2,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                      const SizedBox(height: 10),
                                      Divider(height: 1, color: primary.withOpacity(0.12)),
                                      const SizedBox(height: 14),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.phone, color: primary.withOpacity(0.5), size: 22),
                                          const SizedBox(width: 8),
                                          Text(
                                            mobile,
                                            style: theme.textTheme.bodyLarge?.copyWith(color: primary.withOpacity(0.7)),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                          ],
                        ),
                      ),
                  ),
                  const SizedBox(height: 32),
                  // Medical info card
                  Text('Medical Info', style: theme.textTheme.titleLarge?.copyWith(color: primary, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: primary.withOpacity(0.13),
                          width: 1.0,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: editing
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.flag, color: primary),
                                      const SizedBox(width: 10),
                                      Text('INR Target Range', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600, color: primary)),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  RangeSlider(
                                    values: inrRange,
                                    min: 1.0,
                                    max: 5.0,
                                    divisions: 40,
                                    labels: RangeLabels(
                                      inrRange.start.toStringAsFixed(1),
                                      inrRange.end.toStringAsFixed(1),
                                    ),
                                    onChanged: (values) {
                                      setState(() {
                                        inrRange = values;
                                      });
                                    },
                                  ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('Min: ${inrRange.start.toStringAsFixed(1)}', style: theme.textTheme.bodyMedium?.copyWith(color: primary)),
                                      Text('Max: ${inrRange.end.toStringAsFixed(1)}', style: theme.textTheme.bodyMedium?.copyWith(color: primary)),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  TextField(
                                    controller: _medicationController,
                                    decoration: InputDecoration(labelText: 'Medication', prefixIcon: Icon(Icons.medication, color: primary)),
                                  ),
                                  const SizedBox(height: 12),
                                  TextField(
                                    controller: _doctorController,
                                    decoration: InputDecoration(labelText: 'Doctor', prefixIcon: Icon(Icons.person_outline, color: primary)),
                                  ),
                                  const SizedBox(height: 12),
                                  TextField(
                                    controller: _medTimeController,
                                    decoration: InputDecoration(labelText: 'Medicine Time (HH:mm)', prefixIcon: Icon(Icons.access_time, color: primary)),
                                    keyboardType: TextInputType.datetime,
                                  ),
                                ],
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.flag, color: primary.withOpacity(0.7)),
                                      const SizedBox(width: 8),
                                      Text('INR Target Range:', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: primary)),
                                      const SizedBox(width: 8),
                                      Text('${inrRange.start.toStringAsFixed(1)} - ${inrRange.end.toStringAsFixed(1)}', style: theme.textTheme.bodyMedium?.copyWith(color: primary)),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  Divider(height: 1, color: primary.withOpacity(0.10)),
                                  const SizedBox(height: 16),
                                  Row(
                                    children: [
                                      Icon(Icons.medication, color: primary.withOpacity(0.7)),
                                      const SizedBox(width: 16),
                                      Text('Medication:', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: primary)),
                                      const SizedBox(width: 8),
                                      Text(medication, style: theme.textTheme.bodyMedium?.copyWith(color: primary)),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  Divider(height: 1, color: primary.withOpacity(0.10)),
                                  const SizedBox(height: 16),
                                  Row(
                                    children: [
                                      Icon(Icons.person_outline, color: primary.withOpacity(0.7)),
                                      const SizedBox(width: 16),
                                      Text('Doctor:', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: primary)),
                                      const SizedBox(width: 8),
                                      Text(doctor, style: theme.textTheme.bodyMedium?.copyWith(color: primary)),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  Divider(height: 1, color: primary.withOpacity(0.10)),
                                  const SizedBox(height: 16),
                                  Row(
                                    children: [
                                      Icon(Icons.access_time, color: primary.withOpacity(0.7)),
                                      const SizedBox(width: 8),
                                      Text('Medicine Time:', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: primary)),
                                      const SizedBox(width: 8),
                                      Text(medTime, style: theme.textTheme.bodyMedium?.copyWith(color: primary)),
                                    ],
                                  ),
                                ],
                              ),
                      ),
                    ),
                  const SizedBox(height: 40),
                  editing
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ElevatedButton.icon(
                              icon: const Icon(Icons.save),
                              label: const Text('Save'),
                              onPressed: _saveEdit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primary,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                                minimumSize: const Size(120, 48),
                                elevation: 4,
                              ),
                            ),
                            const SizedBox(width: 16),
                            OutlinedButton.icon(
                              icon: const Icon(Icons.cancel),
                              label: const Text('Cancel'),
                              onPressed: _cancelEdit,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: primary,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                                minimumSize: const Size(120, 48),
                              ),
                            ),
                          ],
                        )
                      : ElevatedButton.icon(
                          icon: const Icon(Icons.edit),
                          label: const Text('Edit Profile'),
                          onPressed: _startEdit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                            minimumSize: const Size.fromHeight(52),
                            elevation: 4,
                          ),
                        ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
