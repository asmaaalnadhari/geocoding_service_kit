 
class _CacheEntry<T> {
  final T value;
  final DateTime expiresAt;
  _CacheEntry(this.value, this.expiresAt);
}

/// Simple in-memory LRU cache with time-to-live.
class InMemoryCache<T> {
  final int maximumEntries;
  final Duration timeToLive;
  final _store = <String, _CacheEntry<T>>{};

  InMemoryCache({required this.maximumEntries, required this.timeToLive});

  T? get(String key) {
    final entry = _store.remove(key);
    if (entry == null) return null;
    if (DateTime.now().isAfter(entry.expiresAt)) return null;
    _store[key] = entry; // reinsert to update LRU
    return entry.value;
  }

  void set(String key, T value) {
    if (_store.length >= maximumEntries) {
      _store.remove(_store.keys.first);
    }
    _store[key] = _CacheEntry(value, DateTime.now().add(timeToLive));
  }

  void clear() => _store.clear();
}