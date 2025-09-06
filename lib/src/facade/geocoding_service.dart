import 'package:geocoding_service_kit/src/configuration/geocoding_configuration.dart';
import 'package:geocoding_service_kit/src/core/geocoding_error.dart';
import 'package:geocoding_service_kit/src/core/result.dart';
import 'package:geocoding_service_kit/src/domain/interfaces/geocoding_repository_interface.dart';
import 'package:geocoding_service_kit/src/domain/models/address_model.dart';
import 'package:geocoding_service_kit/src/domain/models/geo_point_model.dart';
import 'package:geocoding_service_kit/src/domain/use_cases/forward_geocode_use_case.dart';
import 'package:geocoding_service_kit/src/domain/use_cases/is_service_available_use_case.dart';
import 'package:geocoding_service_kit/src/domain/use_cases/reverse_geocode_use_case.dart';
import 'package:geocoding_service_kit/src/domain/use_cases/set_locale_use_case.dart';
import 'package:geocoding_service_kit/src/infrastructure/provider/baseflow_geocoding_provider.dart';
import 'package:geocoding_service_kit/src/infrastructure/repositories/geocoding_repository.dart';

/// Simple facade you can use anywhere without knowing the internals.
class GeocodingService {
  final GeocodingRepositoryInterface repository;
  final ForwardGeocodeUseCase forwardGeocodeUseCase;
  final ReverseGeocodeUseCase reverseGeocodeUseCase;
  final SetLocaleUseCase setLocaleUseCase;
  final IsServiceAvailableUseCase isServiceAvailableUseCase;

  GeocodingService._({
    required this.repository,
    required this.forwardGeocodeUseCase,
    required this.reverseGeocodeUseCase,
    required this.setLocaleUseCase,
    required this.isServiceAvailableUseCase,
  });

  factory GeocodingService({GeocodingConfiguration configuration = const GeocodingConfiguration()}) {
    final provider = BaseFlowGeocodingProvider();
    final repo = GeocodingRepository(provider, configuration);
    return GeocodingService._(
      repository: repo,
      forwardGeocodeUseCase: ForwardGeocodeUseCase(repo),
      reverseGeocodeUseCase: ReverseGeocodeUseCase(repo),
      setLocaleUseCase: SetLocaleUseCase(repo),
      isServiceAvailableUseCase: IsServiceAvailableUseCase(repo),
    );
  }

  Future<Result<List<GeoPointModel>>> forward(String addressQuery) => forwardGeocodeUseCase(addressQuery);

  Future<Result<List<AddressModel>>> reverse(GeoPointModel point) => reverseGeocodeUseCase(point);

  Future<Result<void>> setLocale(String? localeIdentifier) => setLocaleUseCase(localeIdentifier);

  Future<Result<bool>> isAvailable() => isServiceAvailableUseCase();

  /// Convenience method: address → first coordinate → normalized address fields.
  Future<Result<AddressModel>> forwardToAddress(String addressQuery) async {
    final firstStep = await forward(addressQuery);
    if (firstStep is Failure<List<GeoPointModel>>) return Failure((firstStep as Failure).error);
    final points = (firstStep as Success<List<GeoPointModel>>).value;
    if (points.isEmpty) return Failure(const NotFoundError('No coordinates found for the provided address'));
    final secondStep = await reverse(points.first);
    if (secondStep is Failure<List<AddressModel>>) return Failure((secondStep as Failure).error);
    final addresses = (secondStep as Success<List<AddressModel>>).value;
    if (addresses.isEmpty) return Failure(const NotFoundError('No normalized address found'));
    return Success(addresses.first);
  }

  void clearCache() => repository.clearCache();
}