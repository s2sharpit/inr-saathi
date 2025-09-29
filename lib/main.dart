import 'package:flutter/material.dart';
import 'package:heartsafe_inr/screens/splash.dart';
import 'package:heartsafe_inr/screens/welcome.dart';
import 'package:heartsafe_inr/screens/home.dart';
import 'package:heartsafe_inr/services/appwrite_service.dart';
import 'package:heartsafe_inr/logic/profile_guard_logic.dart';
import 'package:heartsafe_inr/screens/profile.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize Appwrite service
  AppwriteService().init();
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HeartSafe INR',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF009688),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor:
            Colors.blueGrey.shade50, // Less bright background
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFFE3EAF6)),
      ),
      home: StreamBuilder(
        stream: AppwriteService().authStateChanges,
        builder: (ctx, snapshot) {
          // Show splash screen while waiting for auth state
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SplashScreen();
          }

          // If user is authenticated, check profile completeness
          if (snapshot.hasData && snapshot.data != null) {
            return FutureBuilder<bool>(
              future: _checkProfileComplete(),
              builder: (context, profileSnapshot) {
                if (profileSnapshot.connectionState == ConnectionState.waiting) {
                  return const SplashScreen();
                }
                if (profileSnapshot.hasData && profileSnapshot.data == false) {
                  // Show profile screen in edit mode (force completion)
                  return _ForceProfileEditScreen();
                }
                // Profile complete, show home
                return const HomeScreen();
              },
            );
          }

          // If not authenticated, show welcome screen
          return const WelcomeScreen();
        },
      ),
    );
  }
}

Future<bool> _checkProfileComplete() async {
  return await ProfileGuardLogic.isProfileComplete();
}

class _ForceProfileEditScreen extends StatefulWidget {
  @override
  State<_ForceProfileEditScreen> createState() => _ForceProfileEditScreenState();
}

class _ForceProfileEditScreenState extends State<_ForceProfileEditScreen> {
  bool editing = true;

  @override
  Widget build(BuildContext context) {
    // Always show ProfileScreen in edit mode, user cannot leave until profile is complete
    return WillPopScope(
      onWillPop: () async => false, // Prevent back navigation
      child: ProfileScreen(forceEdit: true),
    );
  }
}
