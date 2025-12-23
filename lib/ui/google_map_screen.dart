import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';

class MapSample extends StatefulWidget {
  const MapSample({super.key});

  @override
  State<MapSample> createState() => MapSampleState();
}

class MapSampleState extends State<MapSample> {
  final Completer<GoogleMapController> _controller = Completer<GoogleMapController>();

  // Default initial position (Google Plex)
  static const CameraPosition _kGooglePlex = CameraPosition(
    target: LatLng(37.42796133580664, -122.085749655962),
    zoom: 14.4746,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Map Sample"),
      ),
      body: GoogleMap(
        mapType: MapType.normal,
        initialCameraPosition: _kGooglePlex,
        // OPTIMIZATION: Show the blue dot for user location
        myLocationEnabled: true,
        // OPTIMIZATION: Enable the native Google Maps "My Location" button
        myLocationButtonEnabled: false, // We are using a custom FAB instead
        onMapCreated: (GoogleMapController controller) {
          _controller.complete(controller);
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _goToCurrentPosition, // Fixed: Calls the animation logic
        label: const Text('My Location'), // Fixed: Label matches logic
        icon: const Icon(Icons.my_location), // Fixed: Icon matches logic
      ),
    );
  }

  /// Handles permission checks and moves the camera to the user's location
  Future<void> _goToCurrentPosition() async {
    try {
      // 1. Check if location services are enabled specifically before trying to get position
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        // 2. If disabled, show a snackbar with a button to open settings
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Location services are disabled.'),
              backgroundColor: Colors.red,
              action: SnackBarAction(
                label: 'ENABLE',
                textColor: Colors.white,
                onPressed: () async {
                  // 3. Open the phone's location settings
                  await Geolocator.openLocationSettings();
                },
              ),
            ),
          );
        }
        return; // Stop here
      }

      // 4. If enabled, proceed to get position
      Position position = await _determinePosition();
      final GoogleMapController controller = await _controller.future;

      await controller.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: LatLng(position.latitude, position.longitude),
            zoom: 17,
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  /// Standard Geolocator permission logic
  Future<Position> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error(
          'Location permissions are permanently denied, we cannot request permissions.');
    }

    return await Geolocator.getCurrentPosition();
  }
}