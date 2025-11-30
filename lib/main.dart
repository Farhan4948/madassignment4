import 'dart:io' show File; // Only used on Mobile
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'screens/log_activity_screen.dart';
import 'screens/activity_history_screen.dart';
import 'models/activity.dart';
import 'services/api_service.dart';

void main() {
  runApp(const SmartTrackerApp());
}

class SmartTrackerApp extends StatelessWidget {
  const SmartTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Tracker',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _api = ApiService();
  List<Activity> _activities = [];
  Set<Marker> _markers = {};
  GoogleMapController? _mapController;

  @override
  void initState() {
    super.initState();
    _loadActivities();
  }

  Future<void> _loadActivities() async {
    try {
      final list = await _api.fetchActivities();
      setState(() {
        _activities = list;
        _markers = list
            .map(
              (a) => Marker(
            markerId: MarkerId(a.id),
            position: LatLng(a.latitude, a.longitude),
            infoWindow: a.imagePath != null
                ? InfoWindow(
              title: 'Activity',
              snippet: 'Tap to view image',
              onTap: () => _showImage(a),
            )
                : const InfoWindow(title: 'Activity'),
          ),
        )
            .toSet();
      });
    } catch (e) {
      debugPrint('Error loading activities: $e');
    }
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
            child: const Text('Close'),
          )
        ],
      ),
    );
  }

  void _openLogActivity() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const LogActivityScreen(),
      ),
    );

    if (result != null && result is Activity) {
      setState(() {
        _activities.add(result);
        _markers.add(Marker(
          markerId: MarkerId(result.id),
          position: LatLng(result.latitude, result.longitude),
          infoWindow: result.imagePath != null
              ? InfoWindow(
            title: 'Activity',
            snippet: 'Tap to view image',
            onTap: () => _showImage(result),
          )
              : const InfoWindow(title: 'Activity'),
        ));
      });
    }
  }

  void _openHistory() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ActivityHistoryScreen(),
      ),
    );
    _loadActivities(); // refresh markers after returning
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GoogleMap(
        initialCameraPosition: const CameraPosition(
          target: LatLng(24.8607, 67.0011),
          zoom: 12,
        ),
        markers: _markers,
        onMapCreated: (controller) {
          _mapController = controller;
        },
        myLocationEnabled: true,
        myLocationButtonEnabled: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showOptions,
        label: const Text('Actions'),
        icon: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
    );
  }

  void _showOptions() {
    showModalBottomSheet(
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.add_location),
            title: const Text('Capture Log'),
            onTap: () {
              Navigator.pop(context);
              _openLogActivity();
            },
          ),
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text('Activity History'),
            onTap: () {
              Navigator.pop(context);
              _openHistory();
            },
          ),
        ],
      ),
    );
  }
}
