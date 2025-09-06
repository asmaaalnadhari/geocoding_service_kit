import 'package:geocoding/geocoding.dart' show Location, Placemark;

abstract class GeocodingProviderInterface {
  Future<List<Location>> forwardGeocode(String addressQuery);
  Future<List<Placemark>> reverseGeocode(double latitude, double longitude);
  Future<void> setLocaleIdentifier(String? localeIdentifier);
  Future<bool> isServiceAvailable();
}