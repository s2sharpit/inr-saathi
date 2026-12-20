import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/l10n.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/glass.dart';

const _developer = 's2sharpit';
final _developerSite = Uri.parse('https://s2sharpit.dev');

/// What the app is, the medical disclaimer, where the data lives and who
/// built it.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l;
    final muted = theme.colorScheme.onSurfaceVariant;
    final status = StatusColors.of(context);

    return GlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          leadingWidth: 68,
          leading: Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Center(
              child: DecoratedBox(
                decoration: glassDecoration(context, radius: 24),
                child: const BackButton(),
              ),
            ),
          ),
          title: Text(l.about),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              const Center(child: _AppMark()),
              const SizedBox(height: 16),
              Text(
                l.appName,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: 6),
              Text(
                l.welcomeTagline,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(color: muted),
              ),
              const SizedBox(height: 24),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    InlineNotice(
                      icon: Icons.medical_information_outlined,
                      color: status.below,
                      text: l.disclaimerLong,
                    ),
                    const SizedBox(height: 10),
                    InlineNotice(
                      icon: Icons.phone_android_outlined,
                      color: status.within,
                      text: l.dataOnlyOnPhone,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              const _BuiltBy(),
              const SizedBox(height: 4),
              // Required by the licences of the bundled open-source code.
              Center(
                child: TextButton(
                  onPressed: () => showLicensePage(
                    context: context,
                    applicationName: l.appName,
                    applicationLegalese: l.disclaimerLong,
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: muted,
                    textStyle: theme.textTheme.bodySmall,
                  ),
                  child: Text(l.openSourceLicences),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The heart on the brand gradient, as on the welcome screen.
class _AppMark extends StatelessWidget {
  const _AppMark();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: 84,
        height: 84,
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
          size: 40,
        ),
      ),
    );
  }
}

/// "Built by s2sharpit", with the name linking to the developer's site.
class _BuiltBy extends StatefulWidget {
  const _BuiltBy();

  @override
  State<_BuiltBy> createState() => _BuiltByState();
}

class _BuiltByState extends State<_BuiltBy> {
  late final _tap = TapGestureRecognizer()..onTap = _open;

  Future<void> _open() async {
    bool opened;
    try {
      opened = await launchUrl(
        _developerSite,
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      // No browser, or the plugin isn't available (e.g. after a hot restart).
      opened = false;
    }
    if (!opened && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_developerSite.host)));
    }
  }

  @override
  void dispose() {
    _tap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l;
    final base = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    // The sentence comes from the translation with a {name} placeholder, so
    // Hindi can put the name first.
    final parts = l.builtBy('\u0000').split('\u0000');
    return Semantics(
      link: true,
      label: l.builtBy(_developer),
      onTap: _open,
      child: ExcludeSemantics(
        child: Text.rich(
          TextSpan(
            style: base,
            children: [
              TextSpan(text: parts.first),
              TextSpan(
                text: _developer,
                recognizer: _tap,
                style: TextStyle(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                  decoration: TextDecoration.underline,
                  decorationColor: theme.colorScheme.primary,
                ),
              ),
              if (parts.length > 1) TextSpan(text: parts.last),
            ],
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
