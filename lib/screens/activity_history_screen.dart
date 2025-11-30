import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/activity.dart';
import '../services/api_service.dart';
import 'dart:io';

class ActivityHistoryScreen extends StatefulWidget {
  const ActivityHistoryScreen({super.key});

  @override
  State<ActivityHistoryScreen> createState() => _ActivityHistoryScreenState();
}

class _ActivityHistoryScreenState extends State<ActivityHistoryScreen> {
  final ApiService _api = ApiService();
  List<Activity> _activities = [];
  List<Activity> _filtered = [];
  bool _loading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadActivities();
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filtered = _activities.where((a) {
        final latStr = a.latitude.toString();
        final lngStr = a.longitude.toString();
        return latStr.contains(query) || lngStr.contains(query);
      }).toList();
    });
  }

  Future<void> _loadActivities() async {
    try {
      final list = await _api.fetchActivities();
      setState(() {
        _activities = list;
        _filtered = list;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Future<void> _deleteActivity(Activity activity) async {
    try {
      await _api.deleteActivity(activity.id);
      setState(() {
        _activities.remove(activity);
        _filtered.remove(activity);
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Deleted')));
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Activity History')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Search by lat/lng...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: _filtered.isEmpty
                ? const Center(child: Text('No activities found'))
                : ListView.builder(
              itemCount: _filtered.length,
              itemBuilder: (context, index) {
                final a = _filtered[index];
                Widget leading;
                if (a.imagePath != null) {
                  leading = kIsWeb
                      ? Image.network(a.imagePath!,
                      width: 50, height: 50, fit: BoxFit.cover)
                      : File(a.imagePath!).existsSync()
                      ? Image.file(File(a.imagePath!),
                      width: 50, height: 50, fit: BoxFit.cover)
                      : const Icon(Icons.broken_image);
                } else {
                  leading = const Icon(Icons.location_on,
                      size: 40, color: Colors.blue);
                }
                return Card(
                  margin: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  child: ListTile(
                    leading: leading,
                    title: Text(
                        'Lat: ${a.latitude.toStringAsFixed(4)}, Lng: ${a.longitude.toStringAsFixed(4)}'),
                    subtitle: Text(a.timestamp.toLocal().toString()),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteActivity(a),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
