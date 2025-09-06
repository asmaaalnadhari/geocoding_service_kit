
import 'package:geocoding/geocoding.dart' as geocoding;
import 'geocoding_provider_interface.dart';

class BaseFlowGeocodingProvider implements GeocodingProviderInterface {
  @override
  Future<List<geocoding.Location>> forwardGeocode(String addressQuery) async {
    return geocoding.locationFromAddress(addressQuery);
  }

  @override
  Future<List<geocoding.Placemark>> reverseGeocode(double latitude, double longitude) async {
    return geocoding.placemarkFromCoordinates(latitude, longitude);
  }

  @override
  Future<void> setLocaleIdentifier(String? localeIdentifier) async {
    if (localeIdentifier == null || localeIdentifier.trim().isEmpty) return;
    await geocoding.setLocaleIdentifier(localeIdentifier);
  }

  @override
  Future<bool> isServiceAvailable() => geocoding.isPresent();
}