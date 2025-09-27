import 'package:flutter/material.dart';
import 'package:heartsafe_inr/screens/splash.dart';
import 'package:heartsafe_inr/screens/welcome.dart';
import 'package:heartsafe_inr/screens/home.dart';
import 'package:heartsafe_inr/screens/profile.dart';
import 'package:heartsafe_inr/screens/auth.dart';
import 'package:heartsafe_inr/services/appwrite_service.dart';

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
          seedColor: const Color(0xFF009688), // Deep purple seed color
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
          
          // If user is authenticated, go to home screen
          if (snapshot.hasData && snapshot.data != null) {
            return const HomeScreen();
          }
          
          // If not authenticated, show welcome screen
          return const WelcomeScreen();
        },
      ),
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/auth': (context) => const AuthScreen(),
        '/home': (context) => const HomeScreen(),
        '/welcome': (context) => const WelcomeScreen(),
      },
    );
  }
}
