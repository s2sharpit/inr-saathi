import 'package:flutter/material.dart';
import 'package:heartsafe_inr/screens/profile.dart';
import 'package:heartsafe_inr/widgets/action_bar.dart';
import 'package:heartsafe_inr/widgets/inr_status.dart';
import 'package:heartsafe_inr/widgets/med_checklist.dart';
import 'package:heartsafe_inr/widgets/history.dart';
import 'package:heartsafe_inr/services/appwrite_service.dart';



class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _loading = true;
  List<dynamic> _inrLogs = [];
  List<dynamic> _medLogs = [];
  List<dynamic> _notes = [];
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

      // Latest INR for INRStatus
      if (inrLogs.isNotEmpty) {
        final latest = inrLogs.first;
        _latestInrValue = (latest.data['inrValue'] as num).toDouble();
        _latestInrDate = DateTime.parse(latest.data['\$createdAt']);
      }
      setState(() {
        _inrLogs = inrLogs;
        _medLogs = medLogs;
        _notes = notes;
      });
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
        color: theme.colorScheme.surface.withAlpha(10),
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12.0, 16.0, 12.0, 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      INRStatus(
                        dateTime: _latestInrDate,
                        inrValue: _latestInrValue,
                        minTarget: _minTarget,
                        maxTarget: _maxTarget,
                      ),
                      const SizedBox(height: 20),
                      ActionBar(onDataChanged: _fetchData),
                      const SizedBox(height: 20),
                      const MedicationChecklist(),
                      const SizedBox(height: 20),
                      HistorySection(
                        inrLogs: _inrLogs,
                        medLogs: _medLogs,
                        notes: _notes,
                        minTarget: _minTarget,
                        maxTarget: _maxTarget,
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
