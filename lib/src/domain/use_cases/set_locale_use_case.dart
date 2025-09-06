import 'package:geocoding_service_kit/src/core/result.dart';
import 'package:geocoding_service_kit/src/domain/interfaces/geocoding_repository_interface.dart';

class SetLocaleUseCase {
  final GeocodingRepositoryInterface repository;
  const SetLocaleUseCase(this.repository);
  Future<Result<void>> call(String? localeIdentifier) => repository.setLocaleIdentifier(localeIdentifier);
}