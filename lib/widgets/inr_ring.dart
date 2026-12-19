import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../theme/app_theme.dart';
import '../theme/inr_band.dart';
import '../utils/format.dart';

/// Scale shared by the ring and the bar gauge: always shows 1–5, widened so
/// the target range and the value fit with a little room.
(double lo, double hi) inrScale(double value, double min, double max) => (
  math.min(1.0, math.min(min - 0.5, value - 0.3)),
  math.max(5.0, math.max(max + 0.5, value + 0.3)),
);

/// The Today hero: a 270° ring with the target range marked on the outside
/// and the latest value as a teal arc, the number in the middle.
class InrRing extends StatelessWidget {
  const InrRing({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    this.size = 210,
  });

  final double value;
  final double min;
  final double max;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l;
    final status = StatusColors.of(context);
    final band = InrBand.of(value, min, max);
    return Semantics(
      label: l.gaugeSemantics(
        fmtInr(value),
        fmtInr(min),
        fmtInr(max),
        band.label(l),
      ),
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: InrRingPainter(
            value: value,
            min: min,
            max: max,
            track: theme.colorScheme.primary.withValues(alpha: 0.1),
            bandColor: status.within,
            markerColor: band.colorIn(status),
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  child: Text(
                    fmtInr(value),
                    style: theme.textTheme.displayMedium?.copyWith(
                      fontSize: size * 0.27,
                      height: 1,
                      fontWeight: FontWeight.w800,
                      color: band.colorIn(status),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'INR',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class InrRingPainter extends CustomPainter {
  InrRingPainter({
    required this.value,
    required this.min,
    required this.max,
    required this.track,
    required this.bandColor,
    required this.markerColor,
    this.stroke = 14,
  });

  final double value;
  final double min;
  final double max;
  final Color track;
  final Color bandColor;
  final Color markerColor;
  final double stroke;

  static const _start = math.pi * 3 / 4; // 135°, bottom-left
  static const _sweep = math.pi * 3 / 2; // 270°

  @override
  void paint(Canvas canvas, Size size) {
    final (lo, hi) = inrScale(value, min, max);
    double frac(double v) => ((v - lo) / (hi - lo)).clamp(0.0, 1.0);

    final c = size.center(Offset.zero);
    final outer = math.min(size.width, size.height) / 2;
    final bandWidth = stroke * 0.4;
    final r = outer - bandWidth - 6 - stroke / 2;
    final arcRect = Rect.fromCircle(center: c, radius: r);

    Paint strokePaint(double w) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round;

    // Track.
    canvas.drawArc(
      arcRect,
      _start,
      _sweep,
      false,
      strokePaint(stroke)..color = track,
    );

    // Target band, just outside the track.
    final bandR = r + stroke / 2 + 4 + bandWidth / 2;
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: bandR),
      _start + _sweep * frac(min),
      _sweep * (frac(max) - frac(min)),
      false,
      strokePaint(bandWidth)..color = bandColor,
    );

    // Value arc, teal gradient along the sweep.
    final f = frac(value);
    if (f > 0) {
      final shader = SweepGradient(
        startAngle: 0,
        endAngle: math.pi * 2,
        colors: const [AppColors.seed, AppColors.accentDeep],
        transform: const GradientRotation(_start),
      ).createShader(arcRect);
      canvas.drawArc(
        arcRect,
        _start,
        _sweep * f,
        false,
        strokePaint(stroke)..shader = shader,
      );
    }

    // Marker.
    final a = _start + _sweep * f;
    final p = c + Offset(math.cos(a), math.sin(a)) * r;
    canvas.drawCircle(
      p,
      stroke * 0.75,
      Paint()
        ..color = const Color(0x33000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    canvas.drawCircle(p, stroke * 0.72, Paint()..color = Colors.white);
    canvas.drawCircle(p, stroke * 0.38, Paint()..color = markerColor);
  }

  @override
  bool shouldRepaint(InrRingPainter old) =>
      old.value != value ||
      old.min != min ||
      old.max != max ||
      old.track != track ||
      old.bandColor != bandColor ||
      old.markerColor != markerColor;
}
