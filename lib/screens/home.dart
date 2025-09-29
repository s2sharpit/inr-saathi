import 'package:flutter/material.dart';
import 'package:heartsafe_inr/screens/profile.dart';
import 'package:heartsafe_inr/widgets/action_bar.dart';
import 'package:heartsafe_inr/widgets/inr_status.dart';
import 'package:heartsafe_inr/widgets/med_checklist.dart';
import 'package:heartsafe_inr/widgets/history.dart';
import 'package:heartsafe_inr/services/appwrite_service.dart';
import 'package:heartsafe_inr/models/history_event.dart';



class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _loading = true;
  List<HistoryEvent> _historyEvents = [];
  double? _latestInrValue;
  DateTime? _latestInrDate;
  double _minTarget = 2.5;
  double _maxTarget = 3.5;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _loading = true);
    try {
      final userId = await AppwriteService().getUserId();
      if (userId == null) return;
      // Fetch profile for INR min/max
      try {
        final profileDoc = await AppwriteService().getUserProfile(userId);
        _minTarget = (profileDoc.data['inr_min'] as num?)?.toDouble() ?? 2.5;
        _maxTarget = (profileDoc.data['inr_max'] as num?)?.toDouble() ?? 3.5;
      } catch (_) {}
      final inrLogs = await AppwriteService().listINRLogs(userId);
      final medLogs = await AppwriteService().listMedicationLogs(userId);
      final notes = await AppwriteService().listHealthNotes(userId);
      List<HistoryEvent> events = [];

      // INR logs
      for (final log in inrLogs) {
        final value = (log.data['inrValue'] as num).toDouble();
        final date = DateTime.parse(log.data['testDate']);
        String status;
        if (value < _minTarget) {
          status = "Below Range";
        } else if (value > _maxTarget) {
          status = "Above Range";
        } else {
          status = "Within Range";
        }
        events.add(HistoryEvent(
          date: "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year % 100}",
          description: "INR reading: $value ($status)",
          icon: value < _minTarget ? Icons.arrow_downward : value > _maxTarget ? Icons.arrow_upward : Icons.check_circle,
          color: value < _minTarget ? Colors.orange : value > _maxTarget ? Colors.red : Colors.green,
        ));
      }

      // Medication logs
      for (final log in medLogs) {
        final date = DateTime.parse(log.data['intakeDate']);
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
      for (final note in notes) {
        final date = DateTime.parse(note.data['createdAt']);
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
      // Latest INR for INRStatus
      if (inrLogs.isNotEmpty) {
        final latest = inrLogs.first;
        _latestInrValue = (latest.data['inrValue'] as num).toDouble();
        _latestInrDate = DateTime.parse(latest.data['testDate']);
      }
      setState(() => _historyEvents = events);
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: theme.colorScheme.primary,
        title: Text(
          'HeartSafe INR',
          style: theme.textTheme.headlineSmall?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w500,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (ctx) => const ProfileScreen()),
              );
            },
          ),
        ],
      ),
      body: Container(
        color: theme.colorScheme.surface.withOpacity(0.04),
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12.0, 16.0, 12.0, 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      INRStatus(
                        dateTime: _latestInrDate != null
                            ? "${_latestInrDate!.day.toString().padLeft(2, '0')}/${_latestInrDate!.month.toString().padLeft(2, '0')}/${_latestInrDate!.year % 100} - ${_latestInrDate!.hour.toString().padLeft(2, '0')}:${_latestInrDate!.minute.toString().padLeft(2, '0')}"
                            : "--/--/--",
                        inrValue: _latestInrValue ?? 0.0,
                        minTarget: _minTarget,
                        maxTarget: _maxTarget,
                      ),
                      const SizedBox(height: 20),
                      ActionBar(onDataChanged: _fetchData),
                      const SizedBox(height: 20),
                      const MedicationChecklist(),
                      const SizedBox(height: 20),
                      HistorySection(events: _historyEvents),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
