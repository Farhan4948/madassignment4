import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/activity.dart';
import '../services/local_storage.dart';

class ActivityHistoryScreen extends StatefulWidget {
  const ActivityHistoryScreen({super.key});

  @override
  State<ActivityHistoryScreen> createState() => _ActivityHistoryScreenState();
}

class _ActivityHistoryScreenState extends State<ActivityHistoryScreen> {
  List<Activity> _activities = [];
  List<Activity> _filtered = [];
  final TextEditingController _searchController = TextEditingController();
  bool _loading = true;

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
    final list = await LocalStorage.loadActivities();
    setState(() {
      _activities = list;
      _filtered = list;
      _loading = false;
    });
  }

  Future<void> _deleteActivity(Activity activity) async {
    _activities.remove(activity);
    _filtered.remove(activity);
    await LocalStorage.saveActivities(_activities);
    setState(() {});
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Activity deleted')));
  }

  void _showImage(Activity activity) {
    if (activity.imagePath == null) return;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Activity Image'),
        content: activity.imagePath != null
            ? (kIsWeb
            ? Image.network(activity.imagePath!)
            : File(activity.imagePath!).existsSync()
            ? Image.file(File(activity.imagePath!))
            : const Text('Image not found'))
            : const Text('No image'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'))
        ],
      ),
    );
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
            padding: const EdgeInsets.all(8.0),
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
                final activity = _filtered[index];

                Widget leadingWidget;
                if (activity.imagePath != null) {
                  leadingWidget = kIsWeb
                      ? Image.network(activity.imagePath!,
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                      const Icon(Icons.broken_image))
                      : File(activity.imagePath!).existsSync()
                      ? Image.file(File(activity.imagePath!),
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover)
                      : const Icon(Icons.broken_image);
                } else {
                  leadingWidget = const Icon(Icons.location_on,
                      size: 40, color: Colors.blue);
                }

                return Card(
                  margin: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  child: ListTile(
                    leading: GestureDetector(
                      onTap: () => _showImage(activity),
                      child: leadingWidget,
                    ),
                    title: Text(
                        'Lat: ${activity.latitude.toStringAsFixed(4)}, Lng: ${activity.longitude.toStringAsFixed(4)}'),
                    subtitle: Text(activity.timestamp.toLocal().toString()),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteActivity(activity),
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
