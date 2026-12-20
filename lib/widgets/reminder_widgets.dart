import 'package:flutter/material.dart';

import '../data/repositories.dart';
import '../l10n/l10n.dart';
import '../services/dose_reminders.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import 'app_card.dart';
import 'glass.dart';

/// Shown on Today when the phone keeps dose reminders from arriving (on
/// time), with a button to fix it. Checks again when the app is reopened,
/// e.g. after coming back from the phone's settings.
class ReminderBlockCard extends StatefulWidget {
  const ReminderBlockCard({super.key});

  @override
  State<ReminderBlockCard> createState() => _ReminderBlockCardState();
}

class _ReminderBlockCardState extends State<ReminderBlockCard> {
  late final AppLifecycleListener _lifecycle;
  ReminderBlock _block = ReminderBlock.none;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _check);
    _check();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    ReminderBlock block;
    try {
      block = await DoseReminders.block();
    } catch (_) {
      block = ReminderBlock.none;
    }
    if (mounted && block != _block) setState(() => _block = block);
  }

  Future<void> _fix() async {
    switch (_block) {
      case ReminderBlock.notifications:
        // Once refused twice Android won't ask again: open settings instead.
        if (!await DoseReminders.requestNotifications()) {
          await DoseReminders.openNotificationSettings();
        }
      case ReminderBlock.exactAlarms:
        await DoseReminders.requestExactAlarms();
      case ReminderBlock.none:
        return;
    }
    await _check();
    await DoseReminders.sync(AppData.instance);
  }

  @override
  Widget build(BuildContext context) {
    if (_block == ReminderBlock.none) return const SizedBox.shrink();
    return StreamBuilder<String?>(
      stream: AppData.instance.settings.watch(
        SettingsRepository.remindersEnabled,
      ),
      builder: (context, snap) {
        // Turned off on purpose: nothing to fix.
        if (snap.data == '0') return const SizedBox.shrink();
        final theme = Theme.of(context);
        final l = context.l;
        final warn = StatusColors.of(context).below;
        final notifications = _block == ReminderBlock.notifications;
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconTile(
                      icon: notifications
                          ? Icons.notifications_off_outlined
                          : Icons.alarm_off_outlined,
                      color: warn,
                      size: 42,
                      iconSize: 22,
                      radius: 14,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        notifications
                            ? l.notificationsBlockedTitle
                            : l.exactAlarmsBlockedTitle,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  notifications
                      ? l.notificationsBlockedBody
                      : l.exactAlarmsBlockedBody,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.tonal(
                    onPressed: _fix,
                    child: Text(l.allowAction),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Profile switches: daily reminder and the follow-up an hour later.
class ReminderSettings extends StatelessWidget {
  const ReminderSettings({super.key, required this.medTime});

  /// The daily dose time, "HH:mm".
  final String medTime;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final theme = Theme.of(context);
    final settings = AppData.instance.settings;
    return StreamBuilder<String?>(
      stream: settings.watch(SettingsRepository.remindersEnabled),
      builder: (context, enabledSnap) {
        final enabled = enabledSnap.data != '0';
        return StreamBuilder<String?>(
          stream: settings.watch(SettingsRepository.reminderFollowUp),
          builder: (context, followSnap) {
            final followUp = followSnap.data != '0';
            return AppCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SwitchListTile(
                    secondary: const Icon(Icons.notifications_outlined),
                    title: Text(l.doseReminderSwitch),
                    subtitle: medTime.isEmpty
                        ? null
                        : Text(l.doseReminderHelp(fmtClock(medTime))),
                    value: enabled,
                    onChanged: (on) async {
                      await settings.set(
                        SettingsRepository.remindersEnabled,
                        on ? '1' : '0',
                      );
                      if (on) await DoseReminders.requestNotifications();
                    },
                  ),
                  const Divider(indent: 70, endIndent: 16),
                  SwitchListTile(
                    secondary: const Icon(Icons.notification_add_outlined),
                    title: Text(l.followUpSwitch),
                    subtitle: Text(l.followUpHelp),
                    value: enabled && followUp,
                    onChanged: enabled
                        ? (on) => settings.set(
                            SettingsRepository.reminderFollowUp,
                            on ? '1' : '0',
                          )
                        : null,
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                    child: Text(
                      l.batteryHint,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
