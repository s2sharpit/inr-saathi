import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../widgets/entry_sheets.dart';
import 'profile.dart';
import 'tabs/history_tab.dart';
import 'tabs/inr_tab.dart';
import 'tabs/meds_tab.dart';
import 'tabs/today_tab.dart';

/// Main app shell: four bottom tabs (PRD §6.2), profile in the app bar.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final titles = [l.appName, l.tabInr, l.medicinesTitle, l.tabHistory];
    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_index]),
        actions: [
          IconButton(
            tooltip: l.profile,
            iconSize: 28,
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const ProfileScreen())),
          ),
          const SizedBox(width: 4),
        ],
      ),
      // IndexedStack keeps each tab's scroll position and selections.
      body: IndexedStack(
        index: _index,
        children: const [TodayTab(), InrTab(), MedsTab(), HistoryTab()],
      ),
      floatingActionButton: _index == 1
          ? FloatingActionButton.extended(
              onPressed: () => showInrSheet(context),
              icon: const Icon(Icons.add),
              label: Text(l.addInr),
            )
          : null,
      // Tab labels are capped at 1.3x so they fit under their icons; the
      // icons and screen titles still say where you are.
      bottomNavigationBar: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.today_outlined),
              selectedIcon: const Icon(Icons.today),
              label: l.tabToday,
            ),
            NavigationDestination(
              icon: const Icon(Icons.show_chart_outlined),
              selectedIcon: const Icon(Icons.show_chart),
              label: l.tabInr,
            ),
            NavigationDestination(
              icon: const Icon(Icons.medication_outlined),
              selectedIcon: const Icon(Icons.medication),
              label: l.tabMeds,
            ),
            NavigationDestination(
              icon: const Icon(Icons.history_outlined),
              selectedIcon: const Icon(Icons.history),
              label: l.tabHistory,
            ),
          ],
        ),
      ),
    );
  }
}
