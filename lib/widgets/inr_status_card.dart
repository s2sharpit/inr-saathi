import 'package:flutter/material.dart';

import '../data/repositories.dart';
import '../l10n/l10n.dart';
import '../theme/app_theme.dart';
import '../theme/inr_band.dart';
import '../utils/format.dart';
import 'app_card.dart';
import 'inr_ring.dart';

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
    this.ttr,
  });

  final InrLog? latest;

  /// The reading before [latest], for the trend line.
  final InrLog? previous;
  final double min;
  final double max;
  final VoidCallback onAddReading;

  /// Time in range over the last 3 months (0–1), if it can be computed.
  final double? ttr;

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
    final prev = previous;
    final diff = prev == null
        ? null
        : ((reading.value - prev.value) * 10).round() / 10;

    return AppCard(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.latestInr, style: theme.textTheme.titleMedium),
                    Text(
                      '${fmtRelativeDay(l, reading.measuredAt)} · '
                      '${fmtDateTime(reading.measuredAt)}',
                      style: muted?.copyWith(fontSize: 13),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusPill(band),
            ],
          ),
          const SizedBox(height: 8),
          Center(
            child: InrRing(value: reading.value, min: min, max: max),
          ),
          Text(
            l.yourTargetRange(fmtInr(min), fmtInr(max)),
            textAlign: TextAlign.center,
            style: muted,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: StatTile(
                  value: diff == null
                      ? '–'
                      : diff > 0
                      ? '+${fmtInr(diff)}'
                      : diff < 0
                      ? '−${fmtInr(-diff)}'
                      : '±0',
                  label: prev == null
                      ? l.changeLabel
                      : l.sinceDate(fmtShortDate(prev.measuredAt)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: StatTile(
                  value: ttr == null ? '–' : '${(ttr! * 100).round()}%',
                  label: l.timeInRange3m,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: StatTile(
                  value: '$age',
                  label: l.daysSinceTest(age),
                  valueColor: age > inrTestIntervalDays ? status.below : null,
                ),
              ),
            ],
          ),
          if (band != InrBand.within) ...[
            const SizedBox(height: 12),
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
    final (lo, hi) = inrScale(value, min, max);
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
                        color: theme.colorScheme.primary.withValues(alpha: 0.1),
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
                        border: Border.all(color: Colors.white, width: 3),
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
