import 'package:flutter/material.dart';
import 'package:heartsafe_inr/screens/profile.dart';
import 'package:heartsafe_inr/services/appwrite_service.dart';
import 'package:heartsafe_inr/widgets/action_bar.dart';
import 'package:heartsafe_inr/widgets/inr_status.dart';
import 'package:heartsafe_inr/widgets/med_checklist.dart';
import 'package:heartsafe_inr/widgets/history.dart';
import 'package:heartsafe_inr/data/history_data.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _handleLogout(BuildContext context) async {
    try {
      await AppwriteService().logout();
      if (context.mounted) {
        // StreamBuilder will automatically navigate to welcome screen
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Successfully logged out!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error logging out: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: theme.colorScheme.primary,
        title: Text(
          'HeartSafe INR',
          style: theme.textTheme.headlineSmall?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w500,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (ctx) => const ProfileScreen()),
              );
            },
          ),
          PopupMenuButton(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'logout') {
                _handleLogout(context);
              }
            },
            itemBuilder: (BuildContext context) => [
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, size: 18),
                    SizedBox(width: 8),
                    Text('Logout'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Container(
        color: theme.colorScheme.surface.withOpacity(0.04),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12.0, 16.0, 12.0, 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                INRStatus(
                  dateTime: "24/08/25 - 10:30 AM",
                  inrValue: 2.6,
                  minTarget: 2.5,
                  maxTarget: 3.5,
                ),
                const SizedBox(height: 20),
                ActionBar(),
                const SizedBox(height: 20),
                MedicationChecklist(
                  warfarinReminder: MedicineReminder(
                    name: "Warfarin",
                    isWarfarin: true,
                    days: [1, 2, 3, 4, 5, 6, 7],
                    time: TimeOfDay(hour: 10, minute: 00),
                  ),
                  warfarinDosages: [3.0, 3.5, 4.0, 5.0],
                ),
                const SizedBox(height: 20),
                HistorySection(events: historyEvents),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
