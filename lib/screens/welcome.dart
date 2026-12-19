import 'package:flutter/material.dart';
import 'package:heartsafe_inr/data/repositories.dart';
import 'package:heartsafe_inr/l10n/l10n.dart';
import 'package:heartsafe_inr/screens/profile.dart';

import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/glass.dart';
import '../widgets/inr_ring.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void _getStarted(BuildContext context) {
    // No account needed: data is stored on this device. Set up the profile;
    // once it is saved the app switches to the home screen.
    Navigator.of(context).push(
      MaterialPageRoute(builder: (ctx) => const ProfileScreen(forceEdit: true)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l;
    final isHindi = Localizations.localeOf(context).languageCode == 'hi';
    final muted = theme.colorScheme.onSurfaceVariant;

    return GlassBackground(
      strong: true,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          // Scrolls on small screens or large font sizes; otherwise fills the
          // screen with the button pinned to the bottom.
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 28,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Language switch, written in the other language so a
                      // reader who can't read the current one can find it.
                      Align(
                        alignment: Alignment.centerRight,
                        child: DecoratedBox(
                          decoration: glassDecoration(context, radius: 24),
                          child: TextButton.icon(
                            onPressed: () => AppData.instance.settings.set(
                              SettingsRepository.locale,
                              isHindi ? 'en' : 'hi',
                            ),
                            icon: const Icon(Icons.translate_rounded),
                            label: Text(isHindi ? 'English' : 'हिन्दी'),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Center(child: _Illustration()),
                      const SizedBox(height: 24),
                      Text(
                        l.appName,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.displaySmall,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l.welcomeTagline,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: muted,
                        ),
                      ),
                      const SizedBox(height: 28),
                      _Feature(
                        icon: Icons.show_chart_rounded,
                        title: l.featureInrTitle,
                        text: l.featureInrText,
                      ),
                      _Feature(
                        icon: Icons.medication_rounded,
                        title: l.featureDoseTitle,
                        text: l.featureDoseText,
                      ),
                      _Feature(
                        icon: Icons.edit_note_rounded,
                        title: l.featureNotesTitle,
                        text: l.featureNotesText,
                      ),
                      const Spacer(),
                      const SizedBox(height: 16),
                      Text(
                        l.disclaimerLong,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: muted,
                        ),
                      ),
                      const SizedBox(height: 14),
                      GradientButton(
                        onPressed: () => _getStarted(context),
                        icon: const Icon(Icons.arrow_forward_rounded),
                        label: Text(l.getStarted),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l.noAccountNeeded,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A glass disc holding a target ring with a heart in the middle.
class _Illustration extends StatelessWidget {
  const _Illustration();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = StatusColors.of(context);
    return ExcludeSemantics(
      child: Container(
        width: 184,
        height: 184,
        padding: const EdgeInsets.all(18),
        decoration: glassDecoration(context, radius: 92),
        child: CustomPaint(
          painter: InrRingPainter(
            value: 2.6,
            min: 2.0,
            max: 3.0,
            track: theme.colorScheme.primary.withValues(alpha: 0.1),
            bandColor: status.within,
            markerColor: status.within,
            stroke: 11,
          ),
          child: Center(
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.accentGradient,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.seed.withValues(alpha: 0.35),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(
                Icons.favorite_rounded,
                color: Colors.white,
                size: 32,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  const _Feature({required this.icon, required this.title, required this.text});

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        radius: 22,
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            IconTile(icon: icon, size: 46, iconSize: 22, radius: 15),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 2),
                  Text(
                    text,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
