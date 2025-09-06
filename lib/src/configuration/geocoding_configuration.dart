

class GeocodingConfiguration {
  /// Locale identifier like 'en_US' or 'ar_YE'. If null, the platform default is used.
  final String? localeIdentifier;

  /// Maximum number of entries in each cache (forward and reverse).
  final int maximumCacheEntries;

  /// Cache lifetime in minutes.
  final int cacheTimeToLiveMinutes;

  /// Maximum retry attempts for transient I/O errors.
  final int maximumRetryAttempts;

  /// Base delay (milliseconds) for exponential backoff when retrying.
  final int retryBaseDelayMilliseconds;

  const GeocodingConfiguration({
    this.localeIdentifier,
    this.maximumCacheEntries = 200,
    this.cacheTimeToLiveMinutes = 30,
    this.maximumRetryAttempts = 2,
    this.retryBaseDelayMilliseconds = 400,
  });

  GeocodingConfiguration copyWith({
    String? localeIdentifier,
    int? maximumCacheEntries,
    int? cacheTimeToLiveMinutes,
    int? maximumRetryAttempts,
    int? retryBaseDelayMilliseconds,
  }) {
    return GeocodingConfiguration(
      localeIdentifier: localeIdentifier ?? this.localeIdentifier,
      maximumCacheEntries: maximumCacheEntries ?? this.maximumCacheEntries,
      cacheTimeToLiveMinutes: cacheTimeToLiveMinutes ?? this.cacheTimeToLiveMinutes,
      maximumRetryAttempts: maximumRetryAttempts ?? this.maximumRetryAttempts,
      retryBaseDelayMilliseconds: retryBaseDelayMilliseconds ?? this.retryBaseDelayMilliseconds,
    );
  }
}