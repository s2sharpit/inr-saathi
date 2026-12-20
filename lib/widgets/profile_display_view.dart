import 'package:flutter/material.dart';
import 'package:heartsafe_inr/data/repositories.dart';
import 'package:heartsafe_inr/screens/about.dart';

import '../l10n/l10n.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import 'app_card.dart';
import 'glass.dart';
import 'reminder_widgets.dart';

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

    final status = StatusColors.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Row(
            children: [
              Container(
                width: 64,
                height: 64,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.accentGradient,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.seed.withValues(alpha: 0.3),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Text(
                  _initials.isEmpty ? '?' : _initials,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontSize: 24,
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
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SectionTitle(
          l.treatment,
          trailing: FilledButton.tonalIcon(
            onPressed: onEdit,
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 40),
              padding: const EdgeInsets.symmetric(horizontal: 14),
            ),
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: Text(l.edit),
          ),
        ),
        AppCard(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              _InfoTile(
                icon: Icons.flag_outlined,
                label: l.inrTargetRange,
                value: '${fmtInr(inrRange.start)} – ${fmtInr(inrRange.end)}',
              ),
              const Divider(indent: 70, endIndent: 16),
              _InfoTile(
                icon: Icons.medication_outlined,
                label: l.medicine,
                value: medication,
              ),
              const Divider(indent: 70, endIndent: 16),
              _InfoTile(
                icon: Icons.schedule_outlined,
                label: l.dailyDoseTime,
                value: fmtClock(medTime),
              ),
              const Divider(indent: 70, endIndent: 16),
              _InfoTile(
                icon: Icons.medical_services_outlined,
                label: l.doctor,
                value: doctor,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SectionTitle(l.remindersSection),
        ReminderSettings(medTime: medTime),
        const SizedBox(height: 16),
        SectionTitle(l.language),
        const _LanguagePicker(),
        const SizedBox(height: 16),
        SectionTitle(l.themeSection),
        const _ThemePicker(),
        const SizedBox(height: 20),
        SectionTitle(l.yourData),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InlineNotice(
                icon: Icons.phone_android_outlined,
                color: status.within,
                text: l.dataOnlyOnPhone,
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                icon: const Icon(Icons.delete_forever_outlined),
                label: Text(l.deleteAllData),
                onPressed: () => _handleReset(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: error,
                  side: BorderSide(color: error.withValues(alpha: 0.4)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          onTap: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const AboutScreen())),
          child: Row(
            children: [
              IconTile(
                icon: Icons.info_outline_rounded,
                color: theme.colorScheme.primary,
                size: 40,
                iconSize: 21,
                radius: 13,
              ),
              const SizedBox(width: 14),
              Expanded(child: Text(l.about, style: theme.textTheme.titleSmall)),
              Icon(
                Icons.chevron_right_rounded,
                color: theme.colorScheme.onSurfaceVariant,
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 16, 10),
      child: Row(
        children: [
          IconTile(
            icon: icon,
            color: theme.colorScheme.primary,
            size: 40,
            iconSize: 21,
            radius: 13,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value.isEmpty ? context.l.notSet : value,
              textAlign: TextAlign.end,
              style: theme.textTheme.titleSmall,
            ),
          ),
        ],
      ),
    );
  }
}

/// Follow the phone's language, or choose English / Hindi. Stored on this
/// device only.
class _LanguagePicker extends StatelessWidget {
  const _LanguagePicker();

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final settings = AppData.instance.settings;
    return StreamBuilder<String?>(
      stream: settings.watch(SettingsRepository.locale),
      builder: (context, snap) {
        final current = snap.data ?? '';
        final picker = SegmentedButton<String>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: '', label: Text(l.languageSystemShort)),
            const ButtonSegment(value: 'en', label: Text('English')),
            const ButtonSegment(value: 'hi', label: Text('हिन्दी')),
          ],
          selected: {current},
          onSelectionChanged: (sel) {
            final v = sel.first;
            v.isEmpty
                ? settings.remove(SettingsRepository.locale)
                : settings.set(SettingsRepository.locale, v);
          },
        );
        return _fitPicker(context, picker);
      },
    );
  }
}

/// Fills the width, or scrolls sideways when large text would not fit.
Widget _fitPicker(BuildContext context, Widget picker) {
  if (MediaQuery.textScalerOf(context).scale(16) > 24) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: picker,
    );
  }
  return SizedBox(width: double.infinity, child: picker);
}

/// Phone / Light / Dark. Saved on the phone; the app switches at once.
class _ThemePicker extends StatelessWidget {
  const _ThemePicker();

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final settings = AppData.instance.settings;
    return StreamBuilder<String?>(
      stream: settings.watch(SettingsRepository.themeMode),
      builder: (context, snap) {
        final picker = SegmentedButton<String>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: '',
              icon: const Icon(Icons.brightness_auto_outlined),
              label: Text(l.languageSystemShort),
            ),
            ButtonSegment(
              value: 'light',
              icon: const Icon(Icons.light_mode_outlined),
              label: Text(l.themeLight),
            ),
            ButtonSegment(
              value: 'dark',
              icon: const Icon(Icons.dark_mode_outlined),
              label: Text(l.themeDark),
            ),
          ],
          selected: {snap.data ?? ''},
          onSelectionChanged: (sel) {
            final v = sel.first;
            v.isEmpty
                ? settings.remove(SettingsRepository.themeMode)
                : settings.set(SettingsRepository.themeMode, v);
          },
        );
        return _fitPicker(context, picker);
      },
    );
  }
}
