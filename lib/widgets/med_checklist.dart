import 'package:flutter/material.dart';
import 'package:heartsafe_inr/services/appwrite_service.dart';
import 'package:appwrite/models.dart' as appwrite;

/// Displays the user's warfarin medication schedule, dosage selection, reminders,
/// and confirmation UI in a glassmorphic card style.


class MedicationChecklist extends StatefulWidget {
  const MedicationChecklist({super.key});

  @override
  State<MedicationChecklist> createState() => _MedicationChecklistState();
}

/// Model class for a medicine reminder, including name, days, and time.
class MedicineReminder {
  final String name;
  final bool isWarfarin;
  final List<int> days; // 1=Monday, 7=Sunday
  final bool taken;
  final TimeOfDay time;
  MedicineReminder({
    required this.name,
    this.isWarfarin = false,
    required this.days,
    this.taken = false,
    required this.time,
  });
}

/// State class for MedicationChecklist, manages UI and logic for reminders and dosage.
class _MedicationChecklistState extends State<MedicationChecklist> {
  List<appwrite.Document> _medications = [];
  bool _loading = true;
  Map<String, double?> _selectedDosage = {};
  Map<String, bool> _taken = {};

  @override
  void initState() {
    super.initState();
    _fetchMedications();
  }

  Future<void> _fetchMedications() async {
    setState(() => _loading = true);
    try {
      final meds = await AppwriteService().listMedications();
      setState(() {
        _medications = meds;
        for (final med in meds) {
          _selectedDosage[med.data['\$id']] = null;
          _taken[med.data['\$id']] = false;
        }
      });
    } finally {
      setState(() => _loading = false);
    }
  }

  Widget _buildCard({required Widget child}) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: theme.colorScheme.primary.withOpacity(0.13),
          width: 1.0,
        ),
      ),
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    );
  }

  Widget _buildHeader(appwrite.Document med) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(
          Icons.medication_liquid,
          color: theme.colorScheme.primary,
          size: 32,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                med.data['name'] ?? 'Medication',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
              if (med.data['description'] != null)
                Text(
                  med.data['description'],
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w500,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  /// Builds the dosage selection chips and confirmation UI.
  Widget _buildDosageSelection(appwrite.Document med) {
    final theme = Theme.of(context);
    final medId = med.data['\$id'];
    final dosages = (med.data['dosages'] is List)
        ? List<double>.from((med.data['dosages'] as List).map((e) => (e as num).toDouble()))
        : <double>[3.0, 3.5, 4.0, 5.0];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.medication, color: theme.colorScheme.primary, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                "Select today's dosage",
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 12,
          children: dosages.map((mg) {
            return ChoiceChip(
              label: Text(
                "${mg.toStringAsFixed(1)} mg",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              selected: _selectedDosage[medId] == mg,
              onSelected: (selected) {
                setState(() {
                  _selectedDosage[medId] = selected ? mg : null;
                });
              },
              selectedColor: theme.colorScheme.primary.withOpacity(0.2),
              backgroundColor: theme.colorScheme.surface.withOpacity(0.12),
              labelStyle: TextStyle(
                color: _selectedDosage[medId] == mg
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurface.withOpacity(0.7),
              ),
              elevation: _selectedDosage[medId] == mg ? 2 : 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            );
          }).toList(),
        ),
        if (_selectedDosage[medId] != null)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Row(
              children: [
                Icon(Icons.check, color: theme.colorScheme.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  "Selected: ${_selectedDosage[medId]!.toStringAsFixed(1)} mg",
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const Spacer(),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () async {
                    final userId = await AppwriteService().getUserId();
                    if (userId == null || _selectedDosage[medId] == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Invalid user or dosage'), backgroundColor: Colors.red),
                      );
                      return;
                    }
                    try {
                      await AppwriteService().createMedicationLog(
                        userId: userId,
                        medId: med.$id,
                        dosage: _selectedDosage[medId]?.toDouble() ?? 0.0,
                        intakeDate: DateTime.now(),
                        taken: true,
                      );
                      setState(() {
                        _taken[medId] = true;
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Medication log saved!'), backgroundColor: Colors.green),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error saving medication log: $e'), backgroundColor: Colors.red),
                      );
                    }
                  },
                  child: const Text("Confirm Dosage"),
                ),
              ],
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_medications.isEmpty) {
      return _buildCard(child: const Text('No medications found.'));
    }
    return Column(
      children: _medications.map((med) {
        final medId = med.data['\$id'];
        return Padding(
          padding: const EdgeInsets.only(bottom: 18.0),
          child: _buildCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(med),
                const SizedBox(height: 18),
                _taken[medId] == true
                    ? Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.green, size: 22),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              "Taken for today.",
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                        ],
                      )
                    : _buildDosageSelection(med),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
