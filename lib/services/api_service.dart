import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/activity.dart';

class ApiService {
  final String baseUrl = 'https://your-api.com'; // Replace with your API URL

  // Fetch activities
  Future<List<Activity>> fetchActivities() async {
    final response = await http.get(Uri.parse('$baseUrl/activities'));

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((json) => Activity.fromJson(json)).toList();
    } else {
      throw Exception('Failed to fetch activities');
    }
  }

  // Delete activity
  Future<void> deleteActivity(String id) async {
    final response = await http.delete(Uri.parse('$baseUrl/activities/$id'));

    if (response.statusCode != 200) {
      throw Exception('Failed to delete activity');
    }
  }
}
