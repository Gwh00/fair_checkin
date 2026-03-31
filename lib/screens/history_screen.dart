import 'package:flutter/material.dart';
import '/services/checkin_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Map<String, dynamic>> history = [];

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  Future<void> loadHistory() async {
    final data = await CheckInService.getHistory();

    setState(() {
      history = data.reversed.toList(); // latest first
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.lightBlue,
        foregroundColor: Colors.white,
        title: const Text("Check-In History"),
      ),
      body: history.isEmpty
          ? const Center(child: Text("No check-ins yet"))
          : ListView.builder(
              itemCount: history.length,
              itemBuilder: (context, index) {
                final item = history[index];

                return ListTile(
                  leading: const Icon(Icons.location_on),
                  title: Text(item["location"]),
                  subtitle: Text(item["time"]),
                );
              },
            ),
    );
  }
}
