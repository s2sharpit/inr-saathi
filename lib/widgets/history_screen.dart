import 'package:flutter/material.dart';
import 'package:heartsafe_inr/models/history_event.dart';

class HistoryScreen extends StatelessWidget {
  final List<HistoryEvent> events;

  const HistoryScreen({super.key, required this.events});

  @override
  Widget build(BuildContext context) {
    Widget historyContent;

    if (events.isEmpty) {
      historyContent = Center(
        child: Text(
          "No history available.",
          style: TextStyle(fontSize: 18, color: Colors.grey[600]),
        ),
      );
    } else {
      historyContent = ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: events.length,
        itemBuilder: (context, index) {
          final event = events[index];
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: ListTile(
              leading: Icon(event.icon, color: event.color),
              title: Text(event.description),
              subtitle: Text(event.date),
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Full History'),
      ),
      body: historyContent,
    );
  }
}