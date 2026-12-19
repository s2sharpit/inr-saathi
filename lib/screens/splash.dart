import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Shown for the moment it takes to open the local database. Matches the
/// Android launch screen (brand color + white heart) so the hand-off is
/// seamless; no fake progress.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.brand,
      body: Center(
        child: Icon(Icons.favorite_rounded, size: 96, color: Colors.white),
      ),
    );
  }
}
