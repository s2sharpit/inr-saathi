import 'package:flutter/material.dart';

/// Displays the user's warfarin medication schedule, dosage selection, reminders,
/// and confirmation UI in a glassmorphic card style.
class MedicationChecklist extends StatefulWidget {
  final MedicineReminder warfarinReminder;
  final List<double> warfarinDosages;

  const MedicationChecklist({
    super.key,
    required this.warfarinReminder,
    required this.warfarinDosages,
  });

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

  /// Builds the header section with medicine name and time.
  Widget _buildHeader() {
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
                widget.warfarinReminder.name,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
              Text(
                "Time: ${widget.warfarinReminder.time.format(context)}",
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

  /// Builds the reminder row shown before medicine time.
  Widget _buildReminderRow(TimeOfDay medTime) {
    return Row(
      children: [
        Icon(Icons.access_time, color: Colors.orange, size: 22),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            "It's almost time for your Warfarin dose at ${medTime.format(context)}.",
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      ],
    );
  }

  /// Builds the button to confirm taking medicine now.
  Widget _buildTakeNowButton(String label) {
    return ElevatedButton.icon(
      icon: const Icon(Icons.medication),
      label: Text(label),
      onPressed: () {
        setState(() {
          warfarinTaken = true;
        });
      },
    );
  }

  /// Builds the dosage selection chips and confirmation UI.
  Widget _buildDosageSelection() {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.medication, color: theme.colorScheme.primary, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                "Select today's Warfarin dosage",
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
          children: widget.warfarinDosages.map((mg) {
            return ChoiceChip(
              label: Text(
                "${mg.toStringAsFixed(1)} mg",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              selected: selectedWarfarinMg == mg,
              onSelected: (selected) {
                setState(() {
                  selectedWarfarinMg = selected ? mg : null;
                });
              },
              selectedColor: theme.colorScheme.primary.withOpacity(0.2),
              backgroundColor: theme.colorScheme.surface.withOpacity(0.12),
              labelStyle: TextStyle(
                color: selectedWarfarinMg == mg
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurface.withOpacity(0.7),
              ),
              elevation: selectedWarfarinMg == mg ? 2 : 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            );
          }).toList(),
        ),
        if (selectedWarfarinMg != null)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Row(
              children: [
                Icon(Icons.check, color: theme.colorScheme.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  "Selected: ${selectedWarfarinMg!.toStringAsFixed(1)} mg",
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
                  onPressed: () {
                    setState(() {
                      warfarinTaken = true;
                    });
                  },
                  child: const Text("Confirm Dosage"),
                ),
              ],
            ),
          ),
      ],
    );
  }

  /// Builds the confirmation row after medicine is taken.
  Widget _buildTakenConfirmation() {
    return Row(
      children: [
        Icon(Icons.check_circle, color: Colors.green, size: 22),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            "Warfarin taken for today.",
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      ],
    );
  }

  bool warfarinTaken = false;
  double? selectedWarfarinMg;
  bool notificationShown = false;

  /// Main build method for the checklist widget.
  @override
  Widget build(BuildContext context) {
    final now = TimeOfDay.now();
    final medTime = widget.warfarinReminder.time;
    final nowDuration = Duration(hours: now.hour, minutes: now.minute);
    final medDuration = Duration(hours: medTime.hour, minutes: medTime.minute);
    final beforeWindowDuration = medDuration - const Duration(minutes: 30);

    Widget cardContent;
    List<Widget> section = [_buildHeader(), const SizedBox(height: 18)];
    if (warfarinTaken) {
      // Show confirmation if medicine has been taken
      section.add(_buildTakenConfirmation());
    } else if (nowDuration < beforeWindowDuration) {
      // Show info and reminder if it's not yet time for medicine
      section.add(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info_outline, color: Colors.grey, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    "Warfarin dose scheduled for ${medTime.format(context)}.",
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              "You will be reminded closer to the time.",
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      );
    } else if (nowDuration >= beforeWindowDuration &&
        nowDuration < medDuration) {
      // Show reminder and take now button if it's close to medicine time
      section.add(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildReminderRow(medTime),
            const SizedBox(height: 12),
            _buildTakeNowButton("Do you want to take medicine now?"),
          ],
        ),
      );
    } else if (nowDuration == medDuration && !notificationShown) {
      // Show notification and take now button at exact medicine time
      notificationShown = true;
      Future.microtask(() {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "It's ${medTime.format(context)}! Time to take your Warfarin.",
            ),
          ),
        );
      });
      section.add(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "It's time for your Warfarin dose.",
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            _buildTakeNowButton("Take Warfarin Now"),
          ],
        ),
      );
    } else if (nowDuration > medDuration) {
      // Show dosage selection if medicine time has passed
      section.add(_buildDosageSelection());
    }
    cardContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: section,
    );
    return _buildCard(child: cardContent);
  }
}
