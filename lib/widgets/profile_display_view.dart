import 'package:flutter/material.dart';
import 'package:heartsafe_inr/services/appwrite_service.dart';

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

  Future<void> _handleLogout(BuildContext context) async {
    try {
      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(),
        ),
      );
      
      await AppwriteService().logout();
      
      if (context.mounted) {
        // Close loading dialog
        Navigator.of(context).pop();
        
        // Pop the profile screen to go back to main app
        Navigator.of(context).pop();
        
        // StreamBuilder will automatically show welcome screen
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
        // Close loading dialog if it's open
        Navigator.of(context).pop();
        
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
    final primary = theme.colorScheme.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Profile info card - display mode
        Text('Account', style: theme.textTheme.titleLarge?.copyWith(color: primary, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: primary.withOpacity(0.13),
              width: 1.0,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 32),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 60,
                  backgroundColor: primary.withOpacity(0.12),
                  child: Icon(Icons.person, size: 60, color: primary),
                ),
                const SizedBox(height: 24),
                Text(
                  name,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: primary,
                    letterSpacing: 1.2,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Divider(height: 1, color: primary.withOpacity(0.12)),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.phone, color: primary.withOpacity(0.5), size: 22),
                    const SizedBox(width: 8),
                    Text(
                      mobile,
                      style: theme.textTheme.bodyLarge?.copyWith(color: primary.withOpacity(0.7)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 32),
        
        // Medical info card - display mode
        Text('Medical Info', style: theme.textTheme.titleLarge?.copyWith(color: primary, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: primary.withOpacity(0.13),
              width: 1.0,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.flag, color: primary.withOpacity(0.7)),
                    const SizedBox(width: 8),
                    Text('INR Target Range:', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: primary)),
                    const SizedBox(width: 8),
                    Text('${inrRange.start.toStringAsFixed(1)} - ${inrRange.end.toStringAsFixed(1)}', style: theme.textTheme.bodyMedium?.copyWith(color: primary)),
                  ],
                ),
                const SizedBox(height: 16),
                Divider(height: 1, color: primary.withOpacity(0.10)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Icon(Icons.medication, color: primary.withOpacity(0.7)),
                    const SizedBox(width: 16),
                    Text('Medication:', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: primary)),
                    const SizedBox(width: 8),
                    Text(medication, style: theme.textTheme.bodyMedium?.copyWith(color: primary)),
                  ],
                ),
                const SizedBox(height: 16),
                Divider(height: 1, color: primary.withOpacity(0.10)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Icon(Icons.person_outline, color: primary.withOpacity(0.7)),
                    const SizedBox(width: 16),
                    Text('Doctor:', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: primary)),
                    const SizedBox(width: 8),
                    Text(doctor, style: theme.textTheme.bodyMedium?.copyWith(color: primary)),
                  ],
                ),
                const SizedBox(height: 16),
                Divider(height: 1, color: primary.withOpacity(0.10)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Icon(Icons.access_time, color: primary.withOpacity(0.7)),
                    const SizedBox(width: 8),
                    Text('Medicine Time:', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: primary)),
                    const SizedBox(width: 8),
                    Text(medTime, style: theme.textTheme.bodyMedium?.copyWith(color: primary)),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 40),
        
        // Edit Profile Button
        ElevatedButton.icon(
          icon: const Icon(Icons.edit),
          label: const Text('Edit Profile'),
          onPressed: onEdit,
          style: ElevatedButton.styleFrom(
            backgroundColor: primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            minimumSize: const Size.fromHeight(52),
            elevation: 4,
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Logout Button
        OutlinedButton.icon(
          icon: const Icon(Icons.logout),
          label: const Text('Logout'),
          onPressed: () => _handleLogout(context),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.red,
            side: const BorderSide(color: Colors.red),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            minimumSize: const Size.fromHeight(52),
          ),
        ),
      ],
    );
  }
}