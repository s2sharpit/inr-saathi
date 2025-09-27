import 'package:flutter/material.dart';
import 'package:heartsafe_inr/screens/welcome.dart';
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
      home: const AuthWrapper(),
      routes: {
        '/profile': (context) => const ProfileScreen(),
        '/auth': (context) => const AuthScreen(),
        '/home': (context) => WelcomeScreen(),
      },
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  final _appwriteService = AppwriteService();
  bool _isLoading = true;
  bool _isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _checkAuthState();
  }

  Future<void> _checkAuthState() async {
    try {
      final isLoggedIn = await _appwriteService.isLoggedIn();
      setState(() {
        _isLoggedIn = isLoggedIn;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoggedIn = false;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    // Always show WelcomeScreen first - it will handle navigation based on auth state
    return WelcomeScreen(isLoggedIn: _isLoggedIn);
  }
}
