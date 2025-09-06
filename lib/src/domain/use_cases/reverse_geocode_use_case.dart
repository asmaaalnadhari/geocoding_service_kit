import 'package:geocoding_service_kit/src/core/result.dart';
import 'package:geocoding_service_kit/src/domain/interfaces/geocoding_repository_interface.dart';
import 'package:geocoding_service_kit/src/domain/models/address_model.dart';
import 'package:geocoding_service_kit/src/domain/models/geo_point_model.dart';

class ReverseGeocodeUseCase {
  final GeocodingRepositoryInterface repository;
  const ReverseGeocodeUseCase(this.repository);
  Future<Result<List<AddressModel>>> call(GeoPointModel point) => repository.reverseGeocode(point);
}