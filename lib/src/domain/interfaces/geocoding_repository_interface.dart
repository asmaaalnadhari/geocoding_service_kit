import 'package:geocoding_service_kit/src/core/result.dart';
import 'package:geocoding_service_kit/src/domain/models/address_model.dart';
import 'package:geocoding_service_kit/src/domain/models/geo_point_model.dart';

abstract class GeocodingRepositoryInterface {
  Future<Result<List<GeoPointModel>>> forwardGeocode(String addressQuery);
  Future<Result<List<AddressModel>>> reverseGeocode(GeoPointModel point);
  Future<Result<void>> setLocaleIdentifier(String? localeIdentifier);
  Future<Result<bool>> isServiceAvailable();
  void clearCache();
}