import 'package:flutter/material.dart';
import 'package:heartsafe_inr/data/repositories.dart';
import 'package:heartsafe_inr/l10n/l10n.dart';
import 'package:heartsafe_inr/screens/profile.dart';

import '../theme/app_theme.dart';
import '../widgets/app_card.dart';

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
    final primary = theme.colorScheme.primary;
    final isHindi = Localizations.localeOf(context).languageCode == 'hi';

    return Scaffold(
      body: SafeArea(
        // Scrolls on small screens or large font sizes; otherwise fills the
        // screen with the button pinned to the bottom.
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - 48,
              ),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Language switch, written in the other language so a
                    // reader who can't read the current one can find it.
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () => AppData.instance.settings.set(
                          SettingsRepository.locale,
                          isHindi ? 'en' : 'hi',
                        ),
                        icon: const Icon(Icons.translate_rounded),
                        label: Text(isHindi ? 'English' : 'हिन्दी'),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: primary,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: primary.withValues(alpha: 0.3),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.favorite_rounded,
                          color: Colors.white,
                          size: 40,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    Text(l.appName, style: theme.textTheme.displaySmall),
                    const SizedBox(height: 8),
                    Text(
                      l.welcomeTagline,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 32),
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
                    const SizedBox(height: 24),
                    InlineNotice(
                      icon: Icons.info_outline,
                      color: StatusColors.of(context).neutral,
                      text: l.disclaimerLong,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => _getStarted(context),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                      ),
                      child: Text(l.getStarted),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l.noAccountNeeded,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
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
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: theme.colorScheme.primary),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(
                  text,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
