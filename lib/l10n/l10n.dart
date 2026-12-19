import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

extension L10nContext on BuildContext {
  /// Translated strings for the current language: `context.l.appName`.
  AppLocalizations get l => AppLocalizations.of(this);
}
