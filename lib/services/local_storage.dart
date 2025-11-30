import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/activity.dart';

class LocalStorage {
  static const String keyActivities = 'activities';

  static Future<List<Activity>> loadActivities() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(keyActivities);
    if (jsonString == null) return [];
    final List list = jsonDecode(jsonString);
    return list.map((e) => Activity.fromJson(e)).toList();
  }

  static Future<void> saveActivities(List<Activity> activities) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString =
    jsonEncode(activities.map((a) => a.toJson()).toList());
    await prefs.setString(keyActivities, jsonString);
  }
}
