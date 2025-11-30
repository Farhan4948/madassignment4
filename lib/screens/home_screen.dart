import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../models/activity.dart';
import '../screens/log_activity_screen.dart';
import '../screens/activity_history_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  GoogleMapController? _mapController;
  LatLng _currentLatLng = const LatLng(0, 0);
  Set<Marker> _markers = {};
  List<Activity> _activities = [];

  @override
  void initState() {
    super.initState();
    _getLocation();
  }

  Future<void> _getLocation() async {
    try {
      Position pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      setState(() {
        _currentLatLng = LatLng(pos.latitude, pos.longitude);
      });
      _mapController?.animateCamera(CameraUpdate.newLatLng(_currentLatLng));
    } catch (e) {
      debugPrint("Location error: $e");
    }
  }

  void _addMarker(Activity activity) {
    Marker marker = Marker(
      markerId: MarkerId(activity.timestamp.toIso8601String()),
      position: LatLng(activity.latitude, activity.longitude),
      infoWindow: InfoWindow(
        title: 'Activity',
        snippet: activity.imagePath != null ? 'Tap to view image' : null,
        onTap: () {
          if (activity.imagePath != null) {
            showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  content: kIsWeb
                      ? Image.network(activity.imagePath!)
                      : File(activity.imagePath!).existsSync()
                      ? Image.file(File(activity.imagePath!))
                      : const Text('Image not found'),
                ));
          }
        },
      ),
    );
    setState(() => _markers.add(marker));
  }

  Future<void> _captureLog() async {
    final Activity? newActivity = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LogActivityScreen()),
    );
    if (newActivity != null) {
      _activities.add(newActivity);
      _addMarker(newActivity);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Activity captured at current location!')),
      );
    }
  }

  void _openHistory() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ActivityHistoryScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GoogleMap(
        initialCameraPosition: CameraPosition(target: _currentLatLng, zoom: 15),
        markers: _markers,
        myLocationEnabled: true,
        myLocationButtonEnabled: true,
        onMapCreated: (controller) => _mapController = controller,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showModalBottomSheet(
              context: context,
              builder: (_) => Wrap(
                children: [
                  ListTile(
                    leading: const Icon(Icons.add_location_alt),
                    title: const Text('Capture Log'),
                    onTap: () {
                      Navigator.pop(context);
                      _captureLog();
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
              ));
        },
        child: const Icon(Icons.menu),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
    );
  }
}
