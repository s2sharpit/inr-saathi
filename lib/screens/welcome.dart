import 'package:flutter/material.dart';
import 'package:heartsafe_inr/widgets/feature_card.dart';
import 'package:heartsafe_inr/screens/home.dart';
import 'package:heartsafe_inr/screens/auth.dart';
import 'package:heartsafe_inr/services/appwrite_service.dart';

class WelcomeScreen extends StatelessWidget {
  final bool isLoggedIn;
  
  const WelcomeScreen({super.key, this.isLoggedIn = false});

  void handleGetStartedAction(BuildContext context) {
    if (isLoggedIn) {
      // Navigate to the home screen if logged in
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (ctx) => const HomeScreen(),
        ),
      );
    } else {
      // Show auth popup if not logged in
      AuthScreen.showAuthDialog(context);
    }
  }

  Future<void> handleLogout(BuildContext context) async {
    try {
      await AppwriteService().logout();
      if (context.mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (ctx) => const AuthScreen(),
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
    final seedColor = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: isLoggedIn ? AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          PopupMenuButton(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'logout') {
                handleLogout(context);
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
      ) : null,
      body: Container(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Hero Section (no Card)
                Column(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: seedColor.withAlpha(90),
                      child: Icon(
                        Icons.favorite,
                        size: 40,
                        color: seedColor,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "HeartSafe INR",
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: seedColor,
                            letterSpacing: 1.2,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Track INR. Stay Safe. Stay Strong.",
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: seedColor.withAlpha(180),
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),

                // Features Section (no Card)
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    FeatureCard(
                      title: "Track Your INR",
                      description:
                          "Monitor your International Normalized Ratio values with color-coded safety indicators.",
                    ),
                    SizedBox(height: 18),
                    FeatureCard(
                      title: "Warfarin Management",
                      description:
                          "Log your medication doses and track your treatment schedule.",
                    ),
                    SizedBox(height: 18),
                    FeatureCard(
                      title: "Health Notes",
                      description:
                          "Record symptoms, side effects, and important health observations.",
                    ),
                  ],
                ),

                // Call to Action Button Section
                Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          handleGetStartedAction(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: seedColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 3,
                        ),
                        child: Text(
                          isLoggedIn ? "Go to Dashboard" : "Get Started",
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Icon(
                              Icons.info_outline,
                              color: Colors.orange,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              "This app is for tracking purposes only and does not replace professional medical advice. Always consult your healthcare provider for medical decisions.",
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              ),
                              textAlign: TextAlign.left,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
