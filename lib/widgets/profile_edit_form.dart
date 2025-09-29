import 'package:flutter/material.dart';

class ProfileEditForm extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController mobileController;
  final TextEditingController medicationController;
  final TextEditingController doctorController;
  final TextEditingController medTimeController;
  final RangeValues inrRange;
  final Function(RangeValues) onInrRangeChanged;
  final VoidCallback onSave;
  final VoidCallback? onCancel;
  final VoidCallback onMedTimeTap;

  const ProfileEditForm({
    super.key,
    required this.nameController,
    required this.mobileController,
    required this.medicationController,
    required this.doctorController,
    required this.medTimeController,
    required this.inrRange,
    required this.onInrRangeChanged,
    required this.onSave,
    required this.onCancel,
    required this.onMedTimeTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Profile info card - editing mode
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
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'Name',
                    prefixIcon: Icon(Icons.person, color: primary),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: mobileController,
                  decoration: InputDecoration(
                    labelText: 'Mobile Number',
                    prefixIcon: Icon(Icons.phone, color: primary),
                  ),
                  keyboardType: TextInputType.phone,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 32),
        
        // Medical info card - editing mode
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.flag, color: primary),
                    const SizedBox(width: 10),
                    Text(
                      'INR Target Range',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: primary,
                      ),
                    ),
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
                  onChanged: onInrRangeChanged,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Min: ${inrRange.start.toStringAsFixed(1)}',
                      style: theme.textTheme.bodyMedium?.copyWith(color: primary),
                    ),
                    Text(
                      'Max: ${inrRange.end.toStringAsFixed(1)}',
                      style: theme.textTheme.bodyMedium?.copyWith(color: primary),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: medicationController,
                  decoration: InputDecoration(
                    labelText: 'Medication',
                    prefixIcon: Icon(Icons.medication, color: primary),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: doctorController,
                  decoration: InputDecoration(
                    labelText: 'Doctor',
                    prefixIcon: Icon(Icons.person_outline, color: primary),
                  ),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: onMedTimeTap,
                  child: AbsorbPointer(
                    child: TextField(
                      controller: medTimeController,
                      decoration: InputDecoration(
                        labelText: 'Medicine Time (HH:mm)',
                        prefixIcon: Icon(Icons.access_time, color: primary),
                      ),
                      keyboardType: TextInputType.datetime,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 40),
        
        // Action buttons
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton.icon(
              icon: const Icon(Icons.save),
              label: const Text('Save'),
              onPressed: onSave,
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                minimumSize: const Size(120, 48),
                elevation: 4,
              ),
            ),
            const SizedBox(width: 16),
            if (onCancel != null)
              OutlinedButton.icon(
                icon: const Icon(Icons.cancel),
                label: const Text('Cancel'),
                onPressed: onCancel,
                style: OutlinedButton.styleFrom(
                  foregroundColor: primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  minimumSize: const Size(120, 48),
                ),
              ),
          ],
        ),
      ],
    );
  }
}