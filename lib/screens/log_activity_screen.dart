import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import '../models/activity.dart';
import '../services/api_service.dart';

class LogActivityScreen extends StatefulWidget {
  const LogActivityScreen({super.key});

  @override
  State<LogActivityScreen> createState() => _LogActivityScreenState();
}

class _LogActivityScreenState extends State<LogActivityScreen> {
  final ImagePicker _picker = ImagePicker();
  XFile? _image;
  final ApiService _api = ApiService();
  Position? _currentPosition;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _getLocation();
  }

  Future<void> _getLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      permission = await Geolocator.requestPermission();
      if (permission != LocationPermission.always &&
          permission != LocationPermission.whileInUse) return;
    }

    Position pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
    setState(() {
      _currentPosition = pos;
    });
  }

  Future<void> _captureImage() async {
    final XFile? photo = await _picker.pickImage(source: ImageSource.camera);
    if (photo != null) setState(() => _image = photo);
  }

  Future<void> _saveActivity() async {
    if (_currentPosition == null) return;

    setState(() => _loading = true);

    Activity activity = Activity(
      id: '', // backend assigns
      latitude: _currentPosition!.latitude,
      longitude: _currentPosition!.longitude,
      timestamp: DateTime.now(),
      imagePath: _image?.path,
    );

    try {
      final saved = await _api.addActivity(activity);
      setState(() => _loading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Activity logged!')));
      Navigator.pop(context, saved);
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Log Activity')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: _currentPosition == null
            ? const Center(child: CircularProgressIndicator())
            : Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
                'Location: ${_currentPosition!.latitude}, ${_currentPosition!.longitude}'),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _captureImage,
              icon: const Icon(Icons.camera_alt),
              label: const Text('Capture Image'),
            ),
            const SizedBox(height: 10),
            if (_image != null)
              kIsWeb
                  ? Image.network(_image!.path, width: 200, height: 200)
                  : Image.file(File(_image!.path),
                  width: 200, height: 200),
            const Spacer(),
            ElevatedButton.icon(
              onPressed: _loading ? null : _saveActivity,
              icon: const Icon(Icons.save),
              label: _loading
                  ? const CircularProgressIndicator()
                  : const Text('Save Activity'),
            )
          ],
        ),
      ),
    );
  }
}
