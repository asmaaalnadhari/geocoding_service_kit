
import 'package:flutter/material.dart';
import 'package:flutter_osm_plugin/flutter_osm_plugin.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';

class OsmYemenMapScreen extends StatefulWidget {
  const OsmYemenMapScreen({super.key});

  @override
  State<OsmYemenMapScreen> createState() => _OsmYemenMapScreenState();
}

class _OsmYemenMapScreenState extends State<OsmYemenMapScreen> {
  // Yemen bounding box (includes Socotra). Tighten east/north for mainland-only.
  static const BoundingBox yemenBounds = BoundingBox(
    north: 19.5,
    south: 12.0,
    west: 42.0,
    east: 55.0,
  );

  // A sensible visual center for Yemen:
  static final GeoPoint yemenCenter =
  GeoPoint(latitude: 15.5, longitude: 48.5);

  late final MapController mapController;

  GeoPoint? selectedLocation;
  final TextEditingController longitudeTextController = TextEditingController();
  final TextEditingController latitudeTextController = TextEditingController();

  // Example dots
  final List<GeoPoint> activeLocations = [
    GeoPoint(latitude: 15.355, longitude: 44.208),
    GeoPoint(latitude: 15.352, longitude: 44.210),
    GeoPoint(latitude: 15.354, longitude: 44.205),
  ];
  final List<GeoPoint> inactiveLocations = [
    GeoPoint(latitude: 15.351, longitude: 44.206),
    GeoPoint(latitude: 15.356, longitude: 44.209),
  ];

  void _onSingleTap() async {
    final GeoPoint? tapped = mapController.listenerMapSingleTapping.value;
    if (tapped == null) return;

    setState(() {
      selectedLocation = tapped;
      longitudeTextController.text = tapped.longitude.toStringAsFixed(6);
      latitudeTextController.text = tapped.latitude.toStringAsFixed(6);
    });

    // Update the "selected_pin" marker group
    await mapController.setStaticPosition([tapped], 'selected_pin'); // :contentReference[oaicite:1]{index=1}
  }

  @override
  void initState() {
    super.initState();

    // Initialize centered on Yemen and restrict panning to Yemen only.
    mapController = MapController.withPosition(
      initPosition: yemenCenter,
      areaLimit: yemenBounds, // hard boundary at creation :contentReference[oaicite:2]{index=2}
    );

    // Extra safety: enforce the limit at runtime (can be removed if you prefer)
    mapController.limitAreaMap(yemenBounds); // lock inside Yemen :contentReference[oaicite:3]{index=3}

    // Listen to single taps on the map
    mapController.listenerMapSingleTapping.addListener(_onSingleTap);
  }

  @override
  void dispose() {
    mapController.listenerMapSingleTapping.removeListener(_onSingleTap);
    longitudeTextController.dispose();
    latitudeTextController.dispose();
    mapController.dispose();
    super.dispose();
  }

  Future<void> _zoomIn() => mapController.zoomIn();   // :contentReference[oaicite:4]{index=4}
  Future<void> _zoomOut() => mapController.zoomOut(); // :contentReference[oaicite:5]{index=5}

  @override
  Widget build(BuildContext context) {
    final int totalPoints =
        activeLocations.length + inactiveLocations.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Yemen Map Picker')),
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

            SizedBox(
              height: 260,
              child: Stack(
                children: [
                  OSMFlutter(
                    controller: mapController,
                    osmOption: OSMOption(
                      showZoomController: false,         // we add custom +/–
                      showContributorBadgeForOSM: true,  // attribution badge
                      zoomOption: const ZoomOption(
                        initZoom: 6.5,                   // shows most of Yemen
                        minZoomLevel: 2,
                        maxZoomLevel: 19,
                        stepZoom: 1.0,
                      ),
                      staticPoints: [
                        // green dots
                        StaticPositionGeoPoint(
                          'active_dots',
                          const MarkerIcon(
                            icon: Icon(Icons.circle, color: Colors.green, size: 10),
                          ),
                          activeLocations,
                        ),
                        // red dots
                        StaticPositionGeoPoint(
                          'inactive_dots',
                          const MarkerIcon(
                            icon: Icon(Icons.circle, color: Colors.red, size: 10),
                          ),
                          inactiveLocations,
                        ),
                        // red pin for selected location
                        StaticPositionGeoPoint(
                          'selected_pin',
                          const MarkerIcon(
                            icon: Icon(Icons.location_on, color: Colors.red, size: 36),
                          ),
                          selectedLocation == null ? const [] : [selectedLocation!],
                        ),
                      ],
                    ),
                    // When map is ready, fit Yemen neatly (padding around edges)
                    onMapIsReady: (ready) async {
                      if (ready) {
                        await mapController.zoomToBoundingBox(
                          yemenBounds,
                          paddinInPixel: 32, // fit whole country with margin :contentReference[oaicite:6]{index=6}
                        );
                      }
                    },
                  ),

                  // Legend (top-left)
                  Positioned(
                    left: 12,
                    top: 12,
                    child: Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.circle, color: Colors.red, size: 10),
                            SizedBox(width: 6),
                            Text('Inactive'),
                            SizedBox(width: 12),
                            Icon(Icons.circle, color: Colors.green, size: 10),
                            SizedBox(width: 6),
                            Text('Active'),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Total points (top-right)
                  Positioned(
                    right: 12,
                    top: 12,
                    child: Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        child: Text('Total Points  $totalPoints'),
                      ),
                    ),
                  ),

                  // + / – zoom controls
                  Positioned(
                    right: 12,
                    bottom: 12,
                    child: PointerInterceptor(
                      child: Column(
                        children: [
                          _roundButton(icon: Icons.add, onPressed: _zoomIn),
                          const SizedBox(height: 8),
                          _roundButton(icon: Icons.remove, onPressed: _zoomOut),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _roundButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Material(
      color: Colors.white,
      elevation: 2,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, size: 22),
        ),
      ),
    );
  }
}
