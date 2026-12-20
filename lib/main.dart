import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' show Intl;

import 'data/database.dart';
import 'data/repositories.dart';
import 'l10n/l10n.dart';
import 'screens/profile.dart';
import 'screens/shell.dart';
import 'screens/splash.dart';
import 'screens/welcome.dart';
import 'services/dose_reminders.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // The bundled font is SIL OFL; list it under About & licences.
  LicenseRegistry.addLicense(() async* {
    final text = await rootBundle.loadString('assets/fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(['Plus Jakarta Sans'], text);
  });
  // All data is stored on this device in a local SQLite database.
  AppData.init(AppDatabase(openAppDatabase()));
  // Dose reminders follow the profile, doses and settings; "today" may
  // have changed while the app was in the background.
  unawaited(DoseReminders.start(AppData.instance));
  AppLifecycleListener(
    onResume: () =>
        unawaited(DoseReminders.sync(AppData.instance).catchError((_) {})),
  );
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    // The chosen theme ('light', 'dark') or null to follow the phone.
    return StreamBuilder<String?>(
      stream: AppData.instance.settings.watch(SettingsRepository.themeMode),
      builder: (context, themeSnap) => _app(themeSnap.data),
    );
  }

  Widget _app(String? theme) {
    // The chosen language ('en', 'hi') or null to follow the phone.
    return StreamBuilder<String?>(
      stream: AppData.instance.settings.watch(SettingsRepository.locale),
      builder: (context, localeSnap) {
        final code = localeSnap.data;
        return MaterialApp(
          onGenerateTitle: (context) => context.l.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: switch (theme) {
            'light' => ThemeMode.light,
            'dark' => ThemeMode.dark,
            _ => ThemeMode.system,
          },
          locale: code == null ? null : Locale(code),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (context, child) {
            // Date formats (month and day names) follow the app's language.
            Intl.defaultLocale = Localizations.localeOf(context).languageCode;
            return child!;
          },
          // The local profile decides where the user lands: no profile ->
          // welcome, incomplete profile -> forced profile edit, otherwise ->
          // the tab shell.
          home: StreamBuilder<UserProfile?>(
            stream: AppData.instance.profile.watch(),
            builder: (ctx, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SplashScreen();
              }
              final profile = snapshot.data;
              if (profile == null) return const WelcomeScreen();
              if (!ProfileRepository.isComplete(profile)) {
                return const PopScope(
                  canPop: false,
                  child: ProfileScreen(forceEdit: true),
                );
              }
              return const AppShell();
            },
          ),
        );
      },
    );
  }
}
