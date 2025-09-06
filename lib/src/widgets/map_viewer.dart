import 'dart:developer';

import 'package:flutter/material.dart';
 import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
/// A simple, reusable map with:
/// - Tap to place a red marker
/// - Optional green/red dot overlays
/// - Custom + / - zoom buttons
class MapViewer extends StatefulWidget {
  const MapViewer({
    super.key,
    this.initialCenter = const LatLng(15.5, 48.5),
    this.initialZoom = 6.5,
    this.selectedLocation,
    this.activeLocations = const [],
    this.inactiveLocations = const [],
    this.onLocationSelected,
    this.height = 260,
  });

  final LatLng initialCenter;
  final double initialZoom;
  final LatLng? selectedLocation;
  final List<LatLng> activeLocations;   // green dots
  final List<LatLng> inactiveLocations; // red dots
  final ValueChanged<LatLng>? onLocationSelected;
  final double height;

  @override
  State<MapViewer> createState() => _MapViewerState();
}

class _MapViewerState extends State<MapViewer> {
  final MapController mapController = MapController();
  double zoomLevel = 14.0;
  LatLng? internalSelectedLocation;

  @override
  void initState() {
    super.initState();
    zoomLevel = widget.initialZoom;
    internalSelectedLocation = widget.selectedLocation;
  }

  void handleTap(TapPosition _, LatLng point) {
    log(internalSelectedLocation.toString(),name: 'TapPosition');
    setState(() => internalSelectedLocation = point);
    widget.onLocationSelected?.call(point);
  }

  void zoomIn() {
    zoomLevel = (zoomLevel + 1).clamp(1.0, 19.0);
    mapController.move(mapController.camera.center, zoomLevel);
    log(zoomLevel.toString(),name: 'mapController');

    setState(() {});
  }

  void zoomOut() {
    zoomLevel = (zoomLevel - 1).clamp(1.0, 19.0);
    mapController.move(mapController.camera.center, zoomLevel);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      child: Stack(
        children: [
          FlutterMap(
            mapController: mapController,
            options: MapOptions(
              initialCenter: widget.initialCenter,
              initialZoom: zoomLevel,
              onTap: handleTap,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.geocoding_service_kit',
              ),

              // Active (green) and Inactive (red) dot overlays
              MarkerLayer(
                markers: [
                  ...widget.activeLocations.map((point) => _dot(point, Colors.green)),
                  ...widget.inactiveLocations.map((point) => _dot(point, Colors.red)),
                ],
              ),

              // Selected red pin (if any)
              if (internalSelectedLocation != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: internalSelectedLocation!,
                      width: 40,
                      height: 40,
                      alignment: Alignment.topCenter,
                      child: const Icon(Icons.location_on, size: 36, color: Colors.red),
                    ),
                  ],
                ),
            ],
          ),

          // + / - zoom buttons
          Positioned(
            right: 12,
            bottom: 12,
            child: Column(
              children: [
                _roundButton(icon: Icons.add, onPressed: zoomIn),
                const SizedBox(height: 8),
                _roundButton(icon: Icons.remove, onPressed: zoomOut),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Marker _dot(LatLng point, Color color) => Marker(
    point: point,
    width: 14,
    height: 14,
    alignment: Alignment.center,
    child: Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
  );

  Widget _roundButton({required IconData icon, required VoidCallback onPressed}) {
    return Material(
      color: Colors.white,
      elevation: 2,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: Padding(padding: const EdgeInsets.all(10), child: Icon(icon, size: 22)),
      ),
    );
  }
}