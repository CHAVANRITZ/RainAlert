
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Android emulator accesses the computer's localhost using 10.0.2.2.
  static const String baseUrl = 'http://10.0.2.2:5000/api';

  static Future<Map<String, dynamic>> getDashboardSummary() async {
    final response = await http.get(
      Uri.parse('$baseUrl/dashboard/summary'),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load dashboard data');
    }
  }

  static Future<List<dynamic>> getRecentReadings({
    int limit = 10,
  }) async {
    final response = await http.get(
      Uri.parse('$baseUrl/dashboard/readings?limit=$limit'),
    );

    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);
      return result['data'] ?? [];
    } else {
      throw Exception('Failed to load sensor readings');
    }
  }

  static Future<List<dynamic>> getAlerts() async {
    final response = await http.get(
      Uri.parse('$baseUrl/alerts'),
    );

    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);
      return result['data'] ?? [];
    } else {
      throw Exception('Failed to load alerts');
    }
  }

  static Future<void> markAlertAsRead(String alertId) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/alerts/$alertId/read'),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to mark alert as read');
    }
  }

  static Future<void> markAllAlertsAsRead() async {
    final response = await http.patch(
      Uri.parse('$baseUrl/alerts/read-all'),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to mark all alerts as read');
    }
  }

  // Register Firebase Installation ID with the backend.
  static Future<void> registerFirebaseDevice({
    required String deviceId,
    required String firebaseInstallationId,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/devices/register'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'deviceId': deviceId,
        'firebaseInstallationId': firebaseInstallationId,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to register Firebase device');
    }
  }

}
