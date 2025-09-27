import 'package:flutter/material.dart';

/// Model for a history event (INR reading, medication, etc.)
class HistoryEvent {
  final String date;
  final String description;
  final IconData icon;
  final Color color;

  HistoryEvent({
    required this.date,
    required this.description,
    required this.icon,
    required this.color,
  });
}
