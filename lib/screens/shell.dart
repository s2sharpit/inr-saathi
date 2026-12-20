import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../data/repositories.dart';
import '../l10n/l10n.dart';
import '../services/dose_reminders.dart';
import '../utils/format.dart';
import '../widgets/entry_sheets.dart';
import '../widgets/glass.dart';
import 'profile.dart';
import 'shell_nav.dart';
import 'tabs/history_tab.dart';
import 'tabs/inr_tab.dart';
import 'tabs/meds_tab.dart';
import 'tabs/today_tab.dart';

/// Main app shell: a Material top bar (tab title + profile avatar on every
/// tab) and four tabs in a docked Material navigation bar.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = ShellTab.today;
  late final Stream<UserProfile?> _profile;

  @override
  void initState() {
    super.initState();
    _profile = AppData.instance.profile.watch();
    WidgetsBinding.instance.addPostFrameCallback((_) => _askForReminders());
  }

  /// Asks once for the notification permission (Android 13+) so dose
  /// reminders can be shown. If refused, Today shows a card to fix it.
  Future<void> _askForReminders() async {
    final settings = AppData.instance.settings;
    if (await settings.get(SettingsRepository.notificationPermissionAsked) !=
        null) {
      return;
    }
    await settings.set(SettingsRepository.notificationPermissionAsked, '1');
    try {
      await DoseReminders.requestNotifications();
      await DoseReminders.sync(AppData.instance);
    } catch (_) {
      // Reminders are unavailable on this device; the app works without.
    }
  }

  void _goTo(int i) => setState(() => _index = i);

  Widget _title(BuildContext context, String firstName) {
    final l = context.l;
    final theme = Theme.of(context);
    return switch (_index) {
      ShellTab.today => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            firstName.isEmpty
                ? greeting(l)
                : l.greetingWithName(greeting(l), firstName),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            DateFormat('EEEE, d MMMM').format(DateTime.now()),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      ShellTab.inr => Text(l.inrTitle),
      ShellTab.meds => Text(l.medicinesTitle),
      _ => Text(l.tabHistory),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    // Back on any other tab returns to Today; back on Today leaves the app.
    return PopScope(
      canPop: _index == ShellTab.today,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goTo(ShellTab.today);
      },
      child: GlassBackground(
        child: ShellNav(
          goTo: _goTo,
          child: StreamBuilder<UserProfile?>(
            stream: _profile,
            builder: (context, snap) {
              final firstName = (snap.data?.name ?? '').trim().split(' ').first;
              return Scaffold(
                backgroundColor: Colors.transparent,
                appBar: AppBar(
                  title: _title(context, firstName),
                  actions: [
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: AvatarButton(
                        initial: firstName.isEmpty
                            ? ''
                            : firstName.characters.first.toUpperCase(),
                        tooltip: l.profile,
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const ProfileScreen(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                // IndexedStack keeps each tab's scroll position and selections.
                body: IndexedStack(
                  index: _index,
                  children: const [
                    TodayTab(),
                    InrTab(),
                    MedsTab(),
                    HistoryTab(),
                  ],
                ),
                // Simple quick fade instead of the default scale-and-spin.
                floatingActionButtonAnimator:
                    FloatingActionButtonAnimator.noAnimation,
                floatingActionButton: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 150),
                  child: _index == ShellTab.inr
                      ? GradientButton(
                          onPressed: () => showInrSheet(context),
                          height: 44,
                          radius: 22,
                          icon: const Icon(Icons.add_rounded, size: 20),
                          label: Text(l.addInr),
                        )
                      : const SizedBox.shrink(),
                ),
                bottomNavigationBar: AppNavBar(
                  selectedIndex: _index,
                  onDestinationSelected: _goTo,
                  destinations: [
                    NavigationDestination(
                      icon: const Icon(Icons.home_outlined),
                      selectedIcon: const Icon(Icons.home_rounded),
                      label: l.tabToday,
                    ),
                    NavigationDestination(
                      icon: const Icon(Icons.monitor_heart_outlined),
                      selectedIcon: const Icon(Icons.monitor_heart),
                      label: l.tabInr,
                    ),
                    NavigationDestination(
                      icon: const Icon(Icons.medication_outlined),
                      selectedIcon: const Icon(Icons.medication),
                      label: l.tabMeds,
                    ),
                    NavigationDestination(
                      icon: const Icon(Icons.history_rounded),
                      selectedIcon: const Icon(Icons.history_rounded),
                      label: l.tabHistory,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
