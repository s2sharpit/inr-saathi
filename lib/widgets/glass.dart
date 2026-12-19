import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Page background for the "calm glass" look: the base color with two large,
/// soft color glows. The glows are radial gradients, so they cost nothing
/// like a blur would.
class GlassBackground extends StatelessWidget {
  const GlassBackground({super.key, required this.child, this.strong = false});

  final Widget child;

  /// Brighter glows, for the welcome screen.
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final g = GlassTokens.of(context);
    final opacity = (g.glowOpacity * (strong ? 1.35 : 1)).clamp(0.0, 1.0);
    Widget glow(Color color, double size) => IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: opacity),
              color.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
    return ColoredBox(
      color: g.background,
      child: Stack(
        children: [
          Positioned(left: -200, top: -200, child: glow(g.glowA, 560)),
          Positioned(right: -240, top: 380, child: glow(g.glowB, 520)),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

/// The frosted surface every card uses: translucent fill, a fine light
/// border and a soft shadow.
BoxDecoration glassDecoration(
  BuildContext context, {
  double radius = 26,
  Color? borderColor,
  double borderWidth = 1,
}) {
  final g = GlassTokens.of(context);
  return BoxDecoration(
    color: g.cardFill,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: borderColor ?? g.cardBorder, width: borderWidth),
    boxShadow: g.shadow,
  );
}

/// A Material [FilledButton] painted with the teal accent gradient.
class GradientButton extends StatelessWidget {
  const GradientButton({
    super.key,
    required this.onPressed,
    required this.label,
    this.icon,
    this.height = 56,
    this.radius = 16,
  });

  final VoidCallback? onPressed;
  final Widget label;
  final Widget? icon;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final style = FilledButton.styleFrom(
      backgroundColor: Colors.transparent,
      disabledBackgroundColor: Colors.transparent,
      foregroundColor: Colors.white,
      shadowColor: Colors.transparent,
      minimumSize: Size(64, height),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: enabled ? AppColors.accentGradient : null,
        color: enabled ? null : Theme.of(context).disabledColor,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: enabled
            ? [
                BoxShadow(
                  color: AppColors.seed.withValues(alpha: 0.3),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ]
            : null,
      ),
      child: icon == null
          ? FilledButton(onPressed: onPressed, style: style, child: label)
          : FilledButton.icon(
              onPressed: onPressed,
              style: style,
              icon: icon,
              label: label,
            ),
    );
  }
}

/// Rounded square holding an icon: gradient-filled, or tinted with [color].
class IconTile extends StatelessWidget {
  const IconTile({
    super.key,
    required this.icon,
    this.color,
    this.size = 50,
    this.iconSize = 24,
    this.radius = 16,
  });

  final IconData icon;

  /// Tint for the tile; null paints the teal gradient with a white icon.
  final Color? color;
  final double size;
  final double iconSize;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final c = color;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: c == null ? AppColors.accentGradient : null,
        color: c?.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Icon(icon, size: iconSize, color: c ?? Colors.white),
    );
  }
}

/// Circle with the user's initial; opens the profile when tapped.
class AvatarButton extends StatelessWidget {
  const AvatarButton({
    super.key,
    required this.initial,
    required this.onPressed,
    required this.tooltip,
  });

  final String initial;
  final VoidCallback onPressed;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: scheme.primaryContainer,
        shape: CircleBorder(
          side: BorderSide(color: GlassTokens.of(context).cardBorder),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: 48,
            height: 48,
            child: Center(
              child: initial.isEmpty
                  ? Icon(Icons.person_rounded, color: scheme.onPrimaryContainer)
                  : Text(
                      initial,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Wide frosted pill with icon beside the label (Today's quick actions).
/// Fills the width it is given, so a row of two reads as one balanced bar.
class GlassPillAction extends StatelessWidget {
  const GlassPillAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: glassDecoration(context, radius: 28),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: 22, color: theme.colorScheme.primary),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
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

/// Material 3 [NavigationBar] docked to the bottom edge, with the app's
/// translucent glass fill and a hairline top border.
class AppNavBar extends StatelessWidget {
  const AppNavBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.destinations,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<NavigationDestination> destinations;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        ),
      ),
      // Tab labels are capped at 1.3x so four of them still fit.
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: onDestinationSelected,
          destinations: destinations,
        ),
      ),
    );
  }
}

/// Dashed circle outline, for missed days.
class DashedCirclePainter extends CustomPainter {
  DashedCirclePainter(this.color, {this.fill});
  final Color color;
  final Color? fill;

  @override
  void paint(Canvas canvas, Size size) {
    final r = math.min(size.width, size.height) / 2 - 1;
    final c = size.center(Offset.zero);
    if (fill != null) canvas.drawCircle(c, r, Paint()..color = fill!);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    const dashes = 12;
    const sweep = math.pi * 2 / dashes;
    for (var i = 0; i < dashes; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r),
        i * sweep,
        sweep * 0.55,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(DashedCirclePainter old) =>
      old.color != color || old.fill != fill;
}
