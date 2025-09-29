import 'package:flutter/material.dart';

import 'package:heartsafe_inr/models/history_event.dart';
import 'package:heartsafe_inr/widgets/history_screen.dart';

/// Displays a history section for past INR readings and medication events in a glassmorphic card style.

class HistorySection extends StatefulWidget {
  final List<dynamic> inrLogs;
  final List<dynamic> medLogs;
  final List<dynamic> notes;
  final double minTarget;
  final double maxTarget;

  const HistorySection({
    super.key,
    required this.inrLogs,
    required this.medLogs,
    required this.notes,
    required this.minTarget,
    required this.maxTarget,
  });

  @override
  State<HistorySection> createState() => _HistorySectionState();
}

class _HistorySectionState extends State<HistorySection> {
  bool expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final events = _buildEvents();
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
                            HistoryScreen(events: events),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 10),
            ..._visibleEvents(context, events),
          ],
        ),
      ),
    );
  }

  List<Widget> _visibleEvents(BuildContext context, List<HistoryEvent> events) {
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

  List<HistoryEvent> _buildEvents() {
    List<HistoryEvent> events = [];
    // INR logs
    for (final log in widget.inrLogs) {
      final value = (log.data['inrValue'] as num).toDouble();
      final date = DateTime.parse(log.data['\$createdAt']);
      String status;
      if (value < widget.minTarget) {
        status = "Below Range";
      } else if (value > widget.maxTarget) {
        status = "Above Range";
      } else {
        status = "Within Range";
      }
      events.add(HistoryEvent(
        date: "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year % 100}",
        description: "INR reading: $value ($status)",
        icon: value < widget.minTarget ? Icons.arrow_downward : value > widget.maxTarget ? Icons.arrow_upward : Icons.check_circle,
        color: value < widget.minTarget ? Colors.orange : value > widget.maxTarget ? Colors.red : Colors.green,
      ));
    }
    // Medication logs
    for (final log in widget.medLogs) {
      final date = DateTime.parse(log.data['\$createdAt']);
      final medName = log.data['medId'] ?? 'Medication';
      final dosage = log.data['dosage'] ?? '';
      final taken = log.data['taken'] == true;
      events.add(HistoryEvent(
        date: "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year % 100}",
        description: taken ? "$medName taken: $dosage" : "$medName missed: $dosage",
        icon: taken ? Icons.medication : Icons.warning,
        color: taken ? Colors.blue : Colors.red,
      ));
    }
    // Health notes
    for (final note in widget.notes) {
      final date = DateTime.parse(note.data['\$createdAt']);
      final title = note.data['title'] ?? 'Note';
      events.add(HistoryEvent(
        date: "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year % 100}",
        description: "Note: $title",
        icon: Icons.note,
        color: Colors.purple,
      ));
    }
    // Sort by date descending (string sort is ok for now)
    events.sort((a, b) => b.date.compareTo(a.date));
    return events;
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
