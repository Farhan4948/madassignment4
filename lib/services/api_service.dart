import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import '../models/activity.dart';

class ApiService {
  static const String baseUrl = "http://localhost:3000";

  Future<List<Activity>> fetchActivities() async {
    final response = await http.get(Uri.parse("$baseUrl/activity"));
    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      return data.map((json) => Activity.fromJson(json)).toList();
    } else {
      throw Exception("Failed to fetch activities");
    }
  }

  Future<Activity> addActivity(Activity activity) async {
    var request = http.MultipartRequest('POST', Uri.parse("$baseUrl/activity"));
    request.fields['latitude'] = activity.latitude.toString();
    request.fields['longitude'] = activity.longitude.toString();
    request.fields['timestamp'] = activity.timestamp.toIso8601String();

    if (activity.imagePath != null && !kIsWeb) {
      request.files.add(await http.MultipartFile.fromPath('image', activity.imagePath!));
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      return Activity.fromJson(json.decode(response.body));
    } else {
      throw Exception("Failed to add activity");
    }
  }

  Future<void> deleteActivity(String id) async {
    final response = await http.delete(Uri.parse("$baseUrl/activity/$id"));
    if (response.statusCode != 200) {
      throw Exception("Failed to delete activity");
    }
  }
}
