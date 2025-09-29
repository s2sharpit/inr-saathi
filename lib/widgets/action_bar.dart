
import 'package:flutter/material.dart';
import 'package:heartsafe_inr/services/appwrite_service.dart';
import 'dart:ui';

class GlassButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final MaterialColor baseColor;
  final VoidCallback onPressed;
  final EdgeInsetsGeometry? padding;
  const GlassButton({
    super.key,
    required this.icon,
    required this.label,
    required this.baseColor,
    required this.onPressed,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.primary.withOpacity(0.13),
          width: 1.0,
        ),
      ),
      child: OutlinedButton.icon(
        icon: Icon(icon, size: 28, color: baseColor.shade700),
        label: Text(label, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: baseColor.shade700)),
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: baseColor.shade700,
          shadowColor: Colors.transparent,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          side: BorderSide(
            color: Colors.transparent,
            width: 0,
          ),
          padding: padding ?? const EdgeInsets.symmetric(vertical: 12),
        ),
        onPressed: onPressed,
      ),
    );
  }
}


class ActionBar extends StatelessWidget {
  final VoidCallback? onDataChanged;
  const ActionBar({Key? key, this.onDataChanged}) : super(key: key);

  void _showEntryDialog({
    required BuildContext context,
    required String title,
    required TextEditingController controller,
    required String labelText,
    String? hintText,
    bool isINR = false,
    void Function(String value, DateTime date, TimeOfDay time)? onSave,
  }) {
    DateTime selectedDate = DateTime.now();
    TimeOfDay selectedTime = TimeOfDay.now();
    String? errorText;
    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(title),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: controller,
                    keyboardType: isINR
                        ? const TextInputType.numberWithOptions(decimal: true)
                        : TextInputType.text,
                    decoration: InputDecoration(
                      labelText: labelText,
                      hintText: hintText,
                      errorText: errorText,
                    ),
                    onChanged: isINR
                        ? (value) {
                            if (value.isEmpty) {
                              setState(() => errorText = null);
                              return;
                            }
                            final doubleValue = double.tryParse(value);
                            setState(() => errorText = doubleValue == null ? 'Please enter a valid number' : null);
                          }
                        : null,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: dialogContext,
                              initialDate: selectedDate,
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                            );
                            if (picked != null) {
                              setState(() => selectedDate = picked);
                            }
                          },
                          child: Chip(
                            label: Text('Date: ${selectedDate.year}/${selectedDate.month}/${selectedDate.day}', style: const TextStyle(fontWeight: FontWeight.w500)),
                            backgroundColor: Colors.grey.shade200,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            final picked = await showTimePicker(
                              context: dialogContext,
                              initialTime: selectedTime,
                            );
                            if (picked != null) {
                              setState(() => selectedTime = picked);
                            }
                          },
                          child: Chip(
                            label: Text('Time: ${selectedTime.format(dialogContext)}', style: const TextStyle(fontWeight: FontWeight.w500)),
                            backgroundColor: Colors.grey.shade200,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (isINR) {
                      final value = controller.text;
                      final doubleValue = double.tryParse(value);
                      if (doubleValue == null) {
                        setState(() => errorText = 'Please enter a valid number');
                        return;
                      }
                    }
                    onSave?.call(controller.text, selectedDate, selectedTime);
                    Navigator.of(dialogContext).pop();
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    final inrController = TextEditingController();
    final noteController = TextEditingController();
    // Use MaterialColor swatches for baseColor
    return Row(
      children: [
        Expanded(
          child: GlassButton(
              icon: Icons.add_chart,
              label: 'Add INR',
              baseColor: Colors.blue,
              onPressed: () {
                _showEntryDialog(
                  context: context,
                  title: 'Add INR Value',
                  controller: inrController,
                  labelText: 'INR Value',
                  isINR: true,
                  onSave: (value, date, time) async {
                    final contextScaffold = context;
                    final userId = await AppwriteService().getUserId();
                    final doubleValue = double.tryParse(value);
                    if (userId == null || doubleValue == null) {
                      ScaffoldMessenger.of(contextScaffold).showSnackBar(
                        const SnackBar(content: Text('Invalid user or INR value'), backgroundColor: Colors.red),
                      );
                      return;
                    }
                    final DateTime testDate = DateTime(
                      date.year, date.month, date.day, time.hour, time.minute);
                    try {
                      await AppwriteService().createINRLog(
                        userId: userId,
                        inrValue: doubleValue,
                        testDate: testDate,
                      );
                      ScaffoldMessenger.of(contextScaffold).showSnackBar(
                        const SnackBar(content: Text('INR value saved!'), backgroundColor: Colors.green),
                      );
                      if (onDataChanged != null) onDataChanged!();
                    } catch (e) {
                      ScaffoldMessenger.of(contextScaffold).showSnackBar(
                        SnackBar(content: Text('Error saving INR: $e'), backgroundColor: Colors.red),
                      );
                    }
                  },
                );
              },
            ),
        ),
          const SizedBox(width: 12),
        Expanded(
            child: GlassButton(
              icon: Icons.note_add,
              label: 'Add Note',
              baseColor: Colors.teal,
              onPressed: () {
                _showEntryDialog(
                  context: context,
                  title: 'Add Health Note',
                  controller: noteController,
                  labelText: 'Health Note',
                  hintText: 'e.g. fever, cough, injury',
                  isINR: false,
                  onSave: (value, date, time) async {
                    final contextScaffold = context;
                    final userId = await AppwriteService().getUserId();
                    if (userId == null || value.trim().isEmpty) {
                      ScaffoldMessenger.of(contextScaffold).showSnackBar(
                        const SnackBar(content: Text('Invalid user or note'), backgroundColor: Colors.red),
                      );
                      return;
                    }
                    // createdAt is not used, so skip
                    try {
                      await AppwriteService().createHealthNote(
                        userId: userId,
                        title: value.trim(),
                        content: '', // You can extend dialog to accept content if needed
                      );
                      ScaffoldMessenger.of(contextScaffold).showSnackBar(
                        const SnackBar(content: Text('Health note saved!'), backgroundColor: Colors.green),
                      );
                      if (onDataChanged != null) onDataChanged!();
                    } catch (e) {
                      ScaffoldMessenger.of(contextScaffold).showSnackBar(
                        SnackBar(content: Text('Error saving note: $e'), backgroundColor: Colors.red),
                      );
                    }
                  },
                );
              },
            ),
          ),
      ],
    );
  }
}
