import 'package:flutter/material.dart';

import 'package:heartsafe_inr/models/history_event.dart';
import 'package:heartsafe_inr/widgets/history_screen.dart';

/// Displays a history section for past INR readings and medication events in a glassmorphic card style.
class HistorySection extends StatefulWidget {
  final List<HistoryEvent> events;

  const HistorySection({super.key, required this.events});

  @override
  State<HistorySection> createState() => _HistorySectionState();
}

class _HistorySectionState extends State<HistorySection> {
  bool expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: theme.colorScheme.primary.withOpacity(0.13),
          width: 1.0,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.history, color: theme.colorScheme.primary, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "History",
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.open_in_full,
                    color: theme.colorScheme.primary,
                  ),
                  tooltip: "Show all history",
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) =>
                            HistoryScreen(events: widget.events),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 10),
            ..._visibleEvents(context),
          ],
        ),
      ),
    );
  }

  List<Widget> _visibleEvents(BuildContext context) {
    final events = widget.events;
    if (expanded) {
      return events.map((event) => _buildEventTile(context, event)).toList();
    } else {
      // Show only the latest 3 events when collapsed
      return events
          .take(3)
          .map((event) => _buildEventTile(context, event))
          .toList();
    }
  }

  /// Builds a tile for each history event.
  Widget _buildEventTile(BuildContext context, HistoryEvent event) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Icon(event.icon, color: event.color, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              event.description,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.black87),
            ),
          ),
          Text(
            event.date,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }
}
