import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class CheckInService {
  static const String key = "checkin_history";

  /// Save check-in (包含 fair name + points)
  static Future<void> addCheckIn(String fairName, int points, String location) async {
    final prefs = await SharedPreferences.getInstance();

    List<String> history = prefs.getStringList(key) ?? [];

    String formattedTime =
        DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now());

    final newEntry = jsonEncode({
      "fair": fairName,
      "points": points,
      "location": location,
      "time": formattedTime,
    });

    history.add(newEntry);

    await prefs.setStringList(key, history);
  }

  /// Retrieve history
  static Future<List<Map<String, dynamic>>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();

    List<String> history = prefs.getStringList(key) ?? [];

    return history
        .map((item) => jsonDecode(item) as Map<String, dynamic>)
        .toList();
  }

  /// Calculate total points
  static Future<int> getTotalPoints() async {
    final history = await getHistory();

    int total = 0;
    for (var item in history) {
      total += item["points"] as int;
    }
    return total;
  }
}