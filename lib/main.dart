import 'package:flutter/material.dart';
import 'package:geocoding_service_kit/src/widgets/map_viewer.dart';

import 'package:latlong2/latlong.dart';

import 'osm_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: OsmYemenMapScreen(),
    );
  }
}

class ExampleMapScreen extends StatefulWidget {
  const ExampleMapScreen({super.key});

  @override
  State<ExampleMapScreen> createState() => _ExampleMapScreenState();
}

class _ExampleMapScreenState extends State<ExampleMapScreen> {
  final TextEditingController longitudeTextController = TextEditingController();
  final TextEditingController latitudeTextController = TextEditingController();

  LatLng initialCenter = const LatLng(15.353, 44.207);
  LatLng? selectedLocation;

  // Example dots
  final List<LatLng> activeLocations = const [
    LatLng(15.355, 44.208),
    LatLng(15.352, 44.210),
    LatLng(15.354, 44.205),
  ];
  final List<LatLng> inactiveLocations = const [
    LatLng(15.351, 44.206),
    LatLng(15.356, 44.209),
  ];

  @override
  void dispose() {
    longitudeTextController.dispose();
    latitudeTextController.dispose();
    super.dispose();
  }

  void handleLocationSelected(LatLng point) {
    setState(() => selectedLocation = point);
    longitudeTextController.text = point.longitude.toStringAsFixed(6);
    latitudeTextController.text = point.latitude.toStringAsFixed(6);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Location Picker')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    readOnly: true,
                    controller: longitudeTextController,
                    decoration: const InputDecoration(
                      labelText: 'Longitude GPS',
                      border: OutlineInputBorder(),
                      filled: true,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    readOnly: true,
                    controller: latitudeTextController,
                    decoration: const InputDecoration(
                      labelText: 'Latitude GPS',
                      border: OutlineInputBorder(),
                      filled: true,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            MapViewer(
              initialCenter: initialCenter,
              initialZoom: 15,
              selectedLocation: selectedLocation,
              activeLocations: activeLocations,
              inactiveLocations: inactiveLocations,
              onLocationSelected: handleLocationSelected,
              height: 260,
            ),
          ],
        ),
      ),
    );
  }
}
