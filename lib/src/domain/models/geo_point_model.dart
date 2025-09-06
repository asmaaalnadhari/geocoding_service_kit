class GeoPointModel {
  final double latitude;
  final double longitude;
  final DateTime? timestampUtc;

  const GeoPointModel({required this.latitude, required this.longitude, this.timestampUtc});

  @override
  String toString() => '($latitude, $longitude)';

  String get cacheKey => '${latitude.toStringAsFixed(6)},${longitude.toStringAsFixed(6)}';
}