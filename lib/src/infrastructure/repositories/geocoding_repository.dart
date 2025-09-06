import 'dart:async';
import 'package:flutter/services.dart';
import 'package:geocoding_service_kit/src/infrastructure/provider/geocoding_provider_interface.dart';
import '../../configuration/geocoding_configuration.dart';
import '../../core/geocoding_error.dart';
import '../../core/result.dart';
import '../../domain/models/address_model.dart';
import '../../domain/models/geo_point_model.dart';
import '../../domain/interfaces/geocoding_repository_interface.dart';
import '../caching/in_memory_cache.dart';
import '../mappers/placemark_to_address_mapper.dart';

class GeocodingRepository implements GeocodingRepositoryInterface {
  final GeocodingProviderInterface provider;
  final GeocodingConfiguration configuration;

  final InMemoryCache<List<GeoPointModel>> forwardCache;
  final InMemoryCache<List<AddressModel>> reverseCache;

  GeocodingRepository(this.provider, this.configuration)
      : forwardCache = InMemoryCache(
    maximumEntries: configuration.maximumCacheEntries,
    timeToLive: Duration(minutes: configuration.cacheTimeToLiveMinutes),
  ),
        reverseCache = InMemoryCache(
          maximumEntries: configuration.maximumCacheEntries,
          timeToLive: Duration(minutes: configuration.cacheTimeToLiveMinutes),
        );

  @override
  Future<Result<List<GeoPointModel>>> forwardGeocode(String addressQuery) async {
    final key = addressQuery.trim().toLowerCase();
    final cached = forwardCache.get(key);
    if (cached != null) return Success(cached);
    try {
      final locations = await _retry(() => provider.forwardGeocode(addressQuery));
      final list = locations
          .map((l) => GeoPointModel(latitude: l.latitude, longitude: l.longitude, timestampUtc: l.timestamp))
          .toList(growable: false);
      if (list.isEmpty) return Failure(const NotFoundError('No coordinates found for the provided address'));
      forwardCache.set(key, list);
      return Success(list);
    } on PlatformException catch (e, st) {
      return Failure(_mapPlatformException(e, st));
    } catch (e, st) {
      return Failure(UnknownError('Forward geocoding failed', cause: e, stackTrace: st));
    }
  }

  @override
  Future<Result<List<AddressModel>>> reverseGeocode(GeoPointModel point) async {
    final key = point.cacheKey;
    final cached = reverseCache.get(key);
    if (cached != null) return Success(cached);
    try {
      final placemarks = await _retry(() => provider.reverseGeocode(point.latitude, point.longitude));
      final list = placemarks.map(PlaceMarkToAddressMapper.fromGeocodingPlaceMark).toList(growable: false);
      if (list.isEmpty) return Failure(const NotFoundError('No address found for the provided coordinates'));
      reverseCache.set(key, list);
      return Success(list);
    } on PlatformException catch (e, st) {
      return Failure(_mapPlatformException(e, st));
    } catch (e, st) {
      return Failure(UnknownError('Reverse geocoding failed', cause: e, stackTrace: st));
    }
  }

  @override
  Future<Result<void>> setLocaleIdentifier(String? localeIdentifier) async {
    try {
      await provider.setLocaleIdentifier(localeIdentifier);
      return const Success(null);
    } catch (e, st) {
      return Failure(UnknownError('Failed to set locale identifier', cause: e, stackTrace: st));
    }
  }

  @override
  Future<Result<bool>> isServiceAvailable() async {
    try {
      final present = await provider.isServiceAvailable();
      return Success(present);
    } catch (e, st) {
      return Failure(UnknownError('Could not check service availability', cause: e, stackTrace: st));
    }
  }

  @override
  void clearCache() {
    forwardCache.clear();
    reverseCache.clear();
  }

  // --- helpers ---
  Future<T> _retry<T>(Future<T> Function() operation) async {
    int attempt = 0;
    while (true) {
      try {
        return await operation();
      } on PlatformException catch (e) {
        attempt++;
        if (!_isRetryable(e) || attempt > configuration.maximumRetryAttempts) rethrow;
        final delay = Duration(milliseconds: configuration.retryBaseDelayMilliseconds * (1 << (attempt - 1)));
        await Future.delayed(delay);
      }
    }
  }

  bool _isRetryable(PlatformException e) {
    final code = (e.code).toUpperCase();
    return code.contains('IO_ERROR') || code.contains('NETWORK') || code.contains('TIMEOUT');
  }

  GeocodingError _mapPlatformException(PlatformException e, StackTrace st) {
    final code = (e.code).toUpperCase();
    if (code.contains('IO_ERROR')) {
      return RateLimitedError('Rate limit or I/O error from platform geocoder', cause: e, stackTrace: st);
    }
    if (code.contains('NOT_FOUND')) {
      return NotFoundError('No results from platform geocoder', cause: e, stackTrace: st);
    }
    if (code.contains('UNAVAILABLE')) {
      return ServiceUnavailableError('Platform geocoder unavailable', cause: e, stackTrace: st);
    }
    return UnknownError('Platform exception: ${e.code}', cause: e, stackTrace: st);
  }
}