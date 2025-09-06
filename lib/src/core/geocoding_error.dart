sealed class GeocodingError implements Exception {
  final String message;
  final Object? cause;
  final StackTrace? stackTrace;
  const GeocodingError(this.message, {this.cause, this.stackTrace});
  @override
  String toString() => 'GeocodingError($message)';
}

class NotFoundError extends GeocodingError {
  const NotFoundError(super.message, {super.cause, super.stackTrace});
}

class RateLimitedError extends GeocodingError {
  const RateLimitedError(super.message, {super.cause, super.stackTrace});
}

class ServiceUnavailableError extends GeocodingError {
  const ServiceUnavailableError(super.message, {super.cause, super.stackTrace});
}

class InvalidInputError extends GeocodingError {
  const InvalidInputError(super.message, {super.cause, super.stackTrace});
}

class PlatformNotSupportedError extends GeocodingError {
  const PlatformNotSupportedError(super.message, {super.cause, super.stackTrace});
}

class UnknownError extends GeocodingError {
  const UnknownError(super.message, {super.cause, super.stackTrace});
}