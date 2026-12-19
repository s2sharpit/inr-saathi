import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import 'app_theme.dart';

/// Where an INR value sits against the user's target range. Always shown with
/// a label and an icon as well as a color (PRD §6.3: never color alone).
enum InrBand {
  below,
  within,
  above;

  static InrBand of(double value, double min, double max) {
    if (value < min) return below;
    if (value > max) return above;
    return within;
  }

  String label(AppLocalizations l) => switch (this) {
    below => l.bandBelow,
    within => l.bandWithin,
    above => l.bandAbove,
  };

  IconData get icon => switch (this) {
    below => Icons.arrow_downward_rounded,
    within => Icons.check_circle_rounded,
    above => Icons.arrow_upward_rounded,
  };

  /// Color for the current theme (light or dark).
  Color colorOf(BuildContext context) => colorIn(StatusColors.of(context));

  Color colorIn(StatusColors c) => switch (this) {
    below => c.below,
    within => c.within,
    above => c.above,
  };
}
