import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/repositories.dart';
import '../l10n/l10n.dart';
import '../theme/app_theme.dart';
import '../theme/inr_band.dart';
import '../utils/format.dart';
import 'app_card.dart';

/// Days after the last reading when an INR test is shown as due (PRD FR-3).
const inrTestIntervalDays = 28;

/// Dashboard card with the latest INR reading and its status (PRD FR-3).
class InrStatusCard extends StatelessWidget {
  const InrStatusCard({
    super.key,
    required this.latest,
    required this.previous,
    required this.min,
    required this.max,
    required this.onAddReading,
  });

  final InrLog? latest;

  /// The reading before [latest], for the trend line.
  final InrLog? previous;
  final double min;
  final double max;
  final VoidCallback onAddReading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l;
    final status = StatusColors.of(context);
    final reading = latest;

    if (reading == null) {
      return AppCard(
        child: EmptyState(
          icon: Icons.water_drop_outlined,
          title: l.noReadingsTitle,
          message: l.noReadingsMessage,
          action: FilledButton.icon(
            onPressed: onAddReading,
            icon: const Icon(Icons.add),
            label: Text(l.addInr),
          ),
        ),
      );
    }

    final band = InrBand.of(reading.value, min, max);
    final color = band.colorOf(context);
    final age = daysAgo(reading.measuredAt);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              Text(l.latestInr, style: theme.textTheme.titleMedium),
              StatusPill(band),
            ],
          ),
          const SizedBox(height: 8),
          // Wrap, not Row, so very large text sizes don't overflow.
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 16,
            runSpacing: 4,
            children: [
              Text(
                fmtInr(reading.value),
                style: theme.textTheme.displayMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fmtRelativeDay(l, reading.measuredAt),
                    style: theme.textTheme.titleSmall,
                  ),
                  Text(fmtDateTime(reading.measuredAt), style: muted),
                ],
              ),
            ],
          ),
          if (previous != null) ...[
            const SizedBox(height: 4),
            _TrendLine(latest: reading, previous: previous!),
          ],
          const SizedBox(height: 16),
          RangeGauge(value: reading.value, min: min, max: max),
          const SizedBox(height: 8),
          Text(l.yourTargetRange(fmtInr(min), fmtInr(max)), style: muted),
          if (band != InrBand.within) ...[
            const SizedBox(height: 16),
            InlineNotice(
              icon: Icons.info_outline,
              color: color,
              text: l.outsideRangeContactDoctor,
            ),
          ],
          if (age > inrTestIntervalDays) ...[
            const SizedBox(height: 12),
            InlineNotice(
              icon: Icons.event_outlined,
              color: status.below,
              text: l.inrTestDue(age),
            ),
          ],
        ],
      ),
    );
  }
}

/// "↗ Up 0.4 from 2.1 on 18 Nov". Neutral color: the direction alone is not
/// good or bad, that depends on the target range.
class _TrendLine extends StatelessWidget {
  const _TrendLine({required this.latest, required this.previous});

  final InrLog latest;
  final InrLog previous;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l;
    final diff = ((latest.value - previous.value) * 10).round() / 10;
    final prev = fmtInr(previous.value);
    final date = fmtShortDate(previous.measuredAt);
    final (IconData icon, String text) = diff > 0
        ? (Icons.trending_up_rounded, l.trendUp(fmtInr(diff), prev, date))
        : diff < 0
        ? (Icons.trending_down_rounded, l.trendDown(fmtInr(-diff), prev, date))
        : (Icons.trending_flat_rounded, l.trendSame(prev, date));
    final color = theme.colorScheme.onSurfaceVariant;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(icon, size: 22, color: color),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

/// Horizontal bar with the target range shaded and a marker at [value].
class RangeGauge extends StatelessWidget {
  const RangeGauge({
    super.key,
    required this.value,
    required this.min,
    required this.max,
  });

  final double value;
  final double min;
  final double max;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = StatusColors.of(context);
    final lo = math.min(1.0, math.min(min - 0.5, value - 0.3));
    final hi = math.max(5.0, math.max(max + 0.5, value + 0.3));
    double frac(double v) => ((v - lo) / (hi - lo)).clamp(0.0, 1.0);
    final band = InrBand.of(value, min, max);

    return Semantics(
      label: context.l.gaugeSemantics(
        fmtInr(value),
        fmtInr(min),
        fmtInr(max),
        band.label(context.l),
      ),
      child: ExcludeSemantics(
        child: SizedBox(
          height: 28,
          child: LayoutBuilder(
            builder: (context, c) {
              final w = c.maxWidth;
              const marker = 22.0;
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 9,
                    height: 10,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ),
                  Positioned(
                    left: w * frac(min),
                    width: w * (frac(max) - frac(min)),
                    top: 9,
                    height: 10,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: status.within.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ),
                  Positioned(
                    left: (w * frac(value) - marker / 2).clamp(0.0, w - marker),
                    top: 3,
                    width: marker,
                    height: marker,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: band.colorIn(status),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: theme.cardTheme.color ?? Colors.white,
                          width: 3,
                        ),
                        boxShadow: const [
                          BoxShadow(color: Color(0x33000000), blurRadius: 4),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
