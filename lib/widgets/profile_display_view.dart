import 'package:flutter/material.dart';
import 'package:heartsafe_inr/data/repositories.dart';

import '../l10n/l10n.dart';
import '../utils/format.dart';
import 'app_card.dart';

class ProfileDisplayView extends StatelessWidget {
  final String name;
  final String mobile;
  final RangeValues inrRange;
  final String medication;
  final String doctor;
  final String medTime;
  final VoidCallback onEdit;

  const ProfileDisplayView({
    super.key,
    required this.name,
    required this.mobile,
    required this.inrRange,
    required this.medication,
    required this.doctor,
    required this.medTime,
    required this.onEdit,
  });

  /// Data lives only on this device, so instead of logging out the user can
  /// erase everything and start over.
  Future<void> _handleReset(BuildContext context) async {
    final l = context.l;
    final error = Theme.of(context).colorScheme.error;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.deleteAllTitle),
        content: Text(l.deleteAllMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: error),
            child: Text(l.deleteEverything),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await AppData.instance.resetAll();
      // The app root sees the profile is gone and shows the welcome screen.
      navigator.popUntil((route) => route.isFirst);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l.couldNotSave('$e'))));
    }
  }

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l;
    final error = theme.colorScheme.error;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Row(
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Text(
                  _initials.isEmpty ? '?' : _initials,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: theme.textTheme.titleLarge),
                    const SizedBox(height: 2),
                    Text(
                      mobile,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SectionTitle(l.treatment),
        Card(
          child: Column(
            children: [
              _InfoTile(
                icon: Icons.flag_outlined,
                label: l.inrTargetRange,
                value: '${fmtInr(inrRange.start)} – ${fmtInr(inrRange.end)}',
              ),
              const Divider(indent: 72),
              _InfoTile(
                icon: Icons.medication_outlined,
                label: l.medicine,
                value: medication,
              ),
              const Divider(indent: 72),
              _InfoTile(
                icon: Icons.schedule_outlined,
                label: l.dailyDoseTime,
                value: fmtClock(medTime),
              ),
              const Divider(indent: 72),
              _InfoTile(
                icon: Icons.medical_services_outlined,
                label: l.doctor,
                value: doctor,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          icon: const Icon(Icons.edit_outlined),
          label: Text(l.editProfile),
          onPressed: onEdit,
        ),
        const SizedBox(height: 20),
        SectionTitle(l.language),
        const _LanguageCard(),
        const SizedBox(height: 20),
        SectionTitle(l.yourData),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InlineNotice(
                icon: Icons.phone_android_outlined,
                text: l.dataOnlyOnPhone,
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                icon: const Icon(Icons.delete_forever_outlined),
                label: Text(l.deleteAllData),
                onPressed: () => _handleReset(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: error,
                  side: BorderSide(color: error.withValues(alpha: 0.5)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      leading: Icon(icon, color: theme.colorScheme.primary),
      title: Text(
        label,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      subtitle: Text(
        value.isEmpty ? context.l.notSet : value,
        style: theme.textTheme.bodyLarge?.copyWith(
          color: theme.colorScheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Follow the phone's language, or choose English / Hindi. Stored on this
/// device only.
class _LanguageCard extends StatelessWidget {
  const _LanguageCard();

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final settings = AppData.instance.settings;
    return StreamBuilder<String?>(
      stream: settings.watch(SettingsRepository.locale),
      builder: (context, snap) {
        final current = snap.data ?? '';
        return Card(
          child: RadioGroup<String>(
            groupValue: current,
            onChanged: (v) {
              if (v == null) return;
              v.isEmpty
                  ? settings.remove(SettingsRepository.locale)
                  : settings.set(SettingsRepository.locale, v);
            },
            child: Column(
              children: [
                RadioListTile<String>(value: '', title: Text(l.languageSystem)),
                const RadioListTile<String>(
                  value: 'en',
                  title: Text('English'),
                ),
                const RadioListTile<String>(
                  value: 'hi',
                  title: Text('हिन्दी (Hindi)'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
