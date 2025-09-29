import 'package:flutter/material.dart';

class INRStatus extends StatelessWidget {
  final DateTime? dateTime;
  final double? inrValue;
  final double minTarget;
  final double maxTarget;

  const INRStatus({
    super.key,
    required this.dateTime,
    required this.inrValue,
    required this.minTarget,
    required this.maxTarget,
  });

  /// Get color based on INR value and target range
  Color getStatusColor(double? inr, double min, double max) {
    if (inr == null) return Colors.grey;
    if (inr < min) {
      return Colors.orange;
    } else if (inr > max) {
      return Colors.red;
    } else {
      return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = getStatusColor(inrValue, minTarget, maxTarget);

    String statusText;
    IconData statusIcon;
    if (inrValue == null) {
      statusText = "No Data";
      statusIcon = Icons.help_outline;
    } else if (inrValue! < minTarget) {
      statusText = "Below Range";
      statusIcon = Icons.arrow_downward;
    } else if (inrValue! > maxTarget) {
      statusText = "Above Range";
      statusIcon = Icons.arrow_upward;
    } else {
      statusText = "Within Range";
      statusIcon = Icons.check_circle;
    }

    String formattedDateTime;
    if (dateTime != null) {
      final d = dateTime!.toLocal();
      formattedDateTime = "${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${(d.year % 100).toString().padLeft(2, '0')} - ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}";
    } else {
      formattedDateTime = "--/--/--";
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.white.withAlpha(46), // 0.18 * 255 = 46
                statusColor.withAlpha(44),  // 0.12 * 255 = 31
                Colors.white.withAlpha(46),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withAlpha(71), // 0.28 * 255 = 71
              width: 1.6,
            ),
            boxShadow: [
              BoxShadow(
                color: statusColor.withAlpha(44), // 0.13 * 255 = 33
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: statusColor.withAlpha(38), // 0.15 * 255 = 38
                        shape: BoxShape.circle,
                      ),
                      padding: const EdgeInsets.all(8),
                      child: Icon(statusIcon, color: statusColor, size: 28),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        "Last INR Status",
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: statusColor.withAlpha(38), // 0.15 * 255 = 38
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: Text(
                        statusText,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: statusColor, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(Icons.calendar_today, size: 18, color: Colors.grey.shade500),
                    const SizedBox(width: 6),
                    Text(
                      formattedDateTime,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade700),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Center(
                  child: Column(
                    children: [
                      Text(
                        inrValue != null ? inrValue.toString() : '--',
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 54,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.flag, size: 16, color: Colors.grey.shade500),
                          const SizedBox(width: 4),
                          Text(
                            "Target Range",
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey.shade600),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            "$minTarget - $maxTarget",
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: statusColor),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ),
    );
  }
}