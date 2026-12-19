import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/repositories.dart';
import '../l10n/l10n.dart';
import '../theme/app_theme.dart';
import '../theme/inr_band.dart';
import '../utils/format.dart';

/// Line chart of INR readings over time with the target range shaded.
/// Tap or drag across it to see a reading's value and date.
class InrChart extends StatefulWidget {
  const InrChart({
    super.key,
    required this.readings,
    required this.min,
    required this.max,
    this.height = 220,
  });

  /// Any order; sorted by measured time before drawing.
  final List<InrLog> readings;
  final double min;
  final double max;
  final double height;

  @override
  State<InrChart> createState() => _InrChartState();
}

class _InrChartState extends State<InrChart> {
  int? _selected;

  List<InrLog> get _sorted =>
      [...widget.readings]
        ..sort((a, b) => a.measuredAt.compareTo(b.measuredAt));

  @override
  void didUpdateWidget(InrChart old) {
    super.didUpdateWidget(old);
    if (old.readings != widget.readings) _selected = null;
  }

  void _select(Offset pos, Size size, List<InrLog> sorted, TextScaler scaler) {
    final layout = _ChartLayout(sorted, widget.min, widget.max, size, scaler);
    var best = 0;
    var bestDist = double.infinity;
    for (var i = 0; i < sorted.length; i++) {
      final d = (layout.x(sorted[i].measuredAt) - pos.dx).abs();
      if (d < bestDist) {
        bestDist = d;
        best = i;
      }
    }
    if (best != _selected) setState(() => _selected = best);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l;
    final status = StatusColors.of(context);
    final sorted = _sorted;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    if (sorted.isEmpty) {
      return SizedBox(
        height: widget.height,
        child: Center(child: Text(l.noReadingsInPeriod, style: muted)),
      );
    }

    final scaler = MediaQuery.textScalerOf(context);
    final inRange = sorted
        .where(
          (r) => InrBand.of(r.value, widget.min, widget.max) == InrBand.within,
        )
        .length;
    final selected = _selected != null && _selected! < sorted.length
        ? sorted[_selected!]
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          label: l.chartSemantics(
            sorted.length,
            inRange,
            fmtInr(sorted.last.value),
          ),
          child: ExcludeSemantics(
            child: SizedBox(
              height: widget.height,
              width: double.infinity,
              child: LayoutBuilder(
                builder: (context, c) {
                  final size = Size(c.maxWidth, widget.height);
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: (d) =>
                        _select(d.localPosition, size, sorted, scaler),
                    onHorizontalDragUpdate: (d) =>
                        _select(d.localPosition, size, sorted, scaler),
                    child: CustomPaint(
                      size: size,
                      painter: _InrChartPainter(
                        readings: sorted,
                        min: widget.min,
                        max: widget.max,
                        selected: _selected,
                        line: theme.colorScheme.primary,
                        grid: theme.colorScheme.onSurface.withValues(
                          alpha: 0.06,
                        ),
                        label: theme.colorScheme.onSurfaceVariant,
                        halo: Colors.white,
                        status: status,
                        textScaler: scaler,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 14,
          runSpacing: 4,
          children: [
            _LegendItem(
              color: status.within.withValues(alpha: 0.25),
              label: l.targetRangeLegend,
              square: true,
            ),
            _LegendItem(color: status.within, label: l.bandWithin),
            _LegendItem(color: status.above, label: l.bandAbove),
            _LegendItem(color: status.below, label: l.bandBelow),
          ],
        ),
        const SizedBox(height: 10),
        // Details of the tapped reading (readable by screen readers too).
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: selected == null
              ? Text(l.chartTapHint, key: const ValueKey('hint'), style: muted)
              : Builder(
                  key: ValueKey(selected.id),
                  builder: (context) {
                    final band = InrBand.of(
                      selected.value,
                      widget.min,
                      widget.max,
                    );
                    return Row(
                      children: [
                        Icon(band.icon, color: band.colorIn(status)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${fmtInr(selected.value)} · ${band.label(l)} · ${fmtDateTime(selected.measuredAt)}',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.label,
    this.square = false,
  });
  final Color color;
  final String label;
  final bool square;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: square ? 14 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(square ? 2 : 4),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// Maps readings to chart coordinates; shared by painting and tap handling.
class _ChartLayout {
  _ChartLayout(
    this.readings,
    double min,
    double max,
    Size size,
    TextScaler scaler,
  ) {
    final values = readings.map((r) => r.value);
    yLo = math.max(
      0.0,
      (math.min(values.reduce(math.min), min) - 0.5).floorToDouble(),
    );
    yHi = (math.max(values.reduce(math.max), max) + 0.5).ceilToDouble();

    tLo = readings.first.measuredAt.millisecondsSinceEpoch.toDouble();
    tHi = readings.last.measuredAt.millisecondsSinceEpoch.toDouble();
    if (tHi - tLo < 1) {
      const day = 86400000.0;
      tLo -= day;
      tHi += day;
    }

    final sample = _ChartLayout.text('10.0', const Color(0xFF000000), scaler);
    final left = sample.width + 10;
    final bottom = sample.height + 10;
    plot = Rect.fromLTRB(left, 10, size.width - 12, size.height - bottom);
  }

  final List<InrLog> readings;
  late final double yLo, yHi, tLo, tHi;
  late final Rect plot;

  double x(DateTime t) =>
      plot.left + (t.millisecondsSinceEpoch - tLo) / (tHi - tLo) * plot.width;
  double y(double v) => plot.bottom - (v - yLo) / (yHi - yLo) * plot.height;

  /// Axis labels are 12 sp, scaled with the system font up to 1.4x.
  static TextPainter text(String s, Color color, TextScaler scaler) =>
      TextPainter(
        text: TextSpan(
          text: s,
          style: TextStyle(
            fontSize: 12,
            color: color,
            fontFamily: appFontFamily,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
        textScaler: scaler.clamp(maxScaleFactor: 1.4),
      )..layout();
}

class _InrChartPainter extends CustomPainter {
  _InrChartPainter({
    required this.readings,
    required this.min,
    required this.max,
    required this.selected,
    required this.line,
    required this.grid,
    required this.label,
    required this.halo,
    required this.status,
    required this.textScaler,
  });

  final List<InrLog> readings;
  final double min;
  final double max;
  final int? selected;
  final Color line;
  final Color grid;
  final Color label;
  final Color halo;
  final StatusColors status;
  final TextScaler textScaler;

  @override
  void paint(Canvas canvas, Size size) {
    final lay = _ChartLayout(readings, min, max, size, textScaler);
    final plot = lay.plot;

    // Target band.
    canvas.drawRect(
      Rect.fromLTRB(plot.left, lay.y(max), plot.right, lay.y(min)),
      Paint()..color = status.within.withValues(alpha: 0.10),
    );
    final bandEdge = Paint()
      ..color = status.within.withValues(alpha: 0.6)
      ..strokeWidth = 1.2;
    for (final v in [min, max]) {
      final y = lay.y(v);
      for (var x = plot.left; x < plot.right; x += 9) {
        canvas.drawLine(
          Offset(x, y),
          Offset(math.min(x + 5, plot.right), y),
          bandEdge,
        );
      }
    }

    // Horizontal grid lines and labels at whole numbers.
    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    final step = (lay.yHi - lay.yLo) > 6 ? 2 : 1;
    for (var v = lay.yLo; v <= lay.yHi; v += step) {
      canvas.drawLine(
        Offset(plot.left, lay.y(v)),
        Offset(plot.right, lay.y(v)),
        gridPaint,
      );
      final tp = _ChartLayout.text(v.toStringAsFixed(0), label, textScaler);
      tp.paint(
        canvas,
        Offset(plot.left - tp.width - 8, lay.y(v) - tp.height / 2),
      );
    }

    // Date labels: first and last.
    final first = _ChartLayout.text(
      fmtShortDate(readings.first.measuredAt),
      label,
      textScaler,
    );
    first.paint(canvas, Offset(plot.left, plot.bottom + 6));
    if (readings.length > 1) {
      final last = _ChartLayout.text(
        fmtShortDate(readings.last.measuredAt),
        label,
        textScaler,
      );
      if (last.width + first.width + 16 < plot.width) {
        last.paint(canvas, Offset(plot.right - last.width, plot.bottom + 6));
      }
    }

    // Selection guide.
    if (selected != null && selected! < readings.length) {
      final sx = lay.x(readings[selected!].measuredAt);
      canvas.drawLine(
        Offset(sx, plot.top),
        Offset(sx, plot.bottom),
        Paint()
          ..color = line.withValues(alpha: 0.5)
          ..strokeWidth = 1.5,
      );
    }

    // Line with a soft gradient area underneath.
    if (readings.length > 1) {
      final pts = [
        for (final r in readings) Offset(lay.x(r.measuredAt), lay.y(r.value)),
      ];
      final path = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (var i = 1; i < pts.length; i++) {
        // Gentle curve: horizontal control points halfway between points.
        final a = pts[i - 1], b = pts[i];
        final mx = (a.dx + b.dx) / 2;
        path.cubicTo(mx, a.dy, mx, b.dy, b.dx, b.dy);
      }
      final area = Path.from(path)
        ..lineTo(pts.last.dx, plot.bottom)
        ..lineTo(pts.first.dx, plot.bottom)
        ..close();
      canvas.drawPath(
        area,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [line.withValues(alpha: 0.22), line.withValues(alpha: 0)],
          ).createShader(plot),
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = line
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    // Points, colored by band; the selected one is larger.
    final radius = readings.length > 60 ? 3.5 : 5.5;
    for (var i = 0; i < readings.length; i++) {
      final r = readings[i];
      final c = Offset(lay.x(r.measuredAt), lay.y(r.value));
      final rad = i == selected ? radius + 3 : radius;
      canvas.drawCircle(c, rad + 2, Paint()..color = halo);
      canvas.drawCircle(
        c,
        rad,
        Paint()..color = InrBand.of(r.value, min, max).colorIn(status),
      );
    }
  }

  @override
  bool shouldRepaint(_InrChartPainter old) =>
      old.readings != readings ||
      old.min != min ||
      old.max != max ||
      old.selected != selected ||
      old.line != line ||
      old.status != status ||
      old.textScaler != textScaler;
}
