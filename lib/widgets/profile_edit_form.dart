import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../utils/format.dart';
import '../utils/input_formatters.dart';
import 'app_card.dart';

class ProfileEditForm extends StatelessWidget {
  final bool isSetup;
  final TextEditingController nameController;
  final TextEditingController mobileController;
  final TextEditingController medicationController;
  final TextEditingController doctorController;
  final TextEditingController medTimeController;
  final RangeValues inrRange;
  final ValueChanged<RangeValues> onInrRangeChanged;
  final VoidCallback onSave;
  final VoidCallback? onCancel;
  final VoidCallback onMedTimeTap;

  const ProfileEditForm({
    super.key,
    this.isSetup = false,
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
    final l = context.l;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isSetup) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              l.setupIntro,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 12),
          InlineNotice(icon: Icons.lock_outline, text: l.noAccountNeeded),
          const SizedBox(height: 8),
        ],
        SectionTitle(l.aboutYou),
        AppCard(
          child: Column(
            children: [
              TextField(
                controller: nameController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l.fullName,
                  prefixIcon: const Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: mobileController,
                keyboardType: TextInputType.phone,
                inputFormatters: mobileNumberFormatters,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l.mobileNumber,
                  hintText: l.mobileHint,
                  prefixText: '+91 ',
                  prefixIcon: const Icon(Icons.phone_outlined),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SectionTitle(l.treatment),
        AppCard(
          child: Column(
            children: [
              TextField(
                controller: medicationController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l.medicine,
                  hintText: l.medicineHint,
                  prefixIcon: const Icon(Icons.medication_outlined),
                ),
              ),
              const SizedBox(height: 12),
              PickerField(
                icon: Icons.schedule_outlined,
                label: l.dailyDoseTime,
                value: medTimeController.text.isEmpty
                    ? l.chooseATime
                    : fmtClock(medTimeController.text),
                onTap: onMedTimeTap,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: doctorController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: l.doctor,
                  prefixIcon: const Icon(Icons.medical_services_outlined),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SectionTitle(l.inrTargetRange),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${fmtInr(inrRange.start)} – ${fmtInr(inrRange.end)}',
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
              Text(
                l.useDoctorRange,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              RangeSlider(
                values: inrRange,
                min: 1.0,
                max: 5.0,
                divisions: 40,
                labels: RangeLabels(
                  fmtInr(inrRange.start),
                  fmtInr(inrRange.end),
                ),
                onChanged: onInrRangeChanged,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('1.0', style: theme.textTheme.bodySmall),
                  Text('5.0', style: theme.textTheme.bodySmall),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: onSave,
          icon: const Icon(Icons.check_rounded),
          label: Text(isSetup ? l.saveAndContinue : l.saveChanges),
        ),
        if (onCancel != null) ...[
          const SizedBox(height: 8),
          TextButton(onPressed: onCancel, child: Text(l.cancel)),
        ],
      ],
    );
  }
}
