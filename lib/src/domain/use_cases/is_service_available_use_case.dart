import 'package:geocoding_service_kit/src/core/result.dart';
import 'package:geocoding_service_kit/src/domain/interfaces/geocoding_repository_interface.dart';

class IsServiceAvailableUseCase {
  final GeocodingRepositoryInterface repository;
  const IsServiceAvailableUseCase(this.repository);
  Future<Result<bool>> call() => repository.isServiceAvailable();
}