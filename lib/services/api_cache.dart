import 'package:shared_preferences.dart';
import 'dart:convert';

/// Simple in-memory cache for API responses
/// Reduces unnecessary API calls and improves app performance
class ApiCache {
  static final Map<String, CacheEntry> _cache = {};
  static const Duration _defaultTtl = Duration(minutes: 5);

  /// Get cached data if available and not expired
  static dynamic get(String key) {
    final entry = _cache[key];
    if (entry == null) return null;
    
    if (DateTime.now().isAfter(entry.expiry)) {
      _cache.remove(key);
      return null;
    }
    
    return entry.data;
  }

  /// Store data in cache with optional TTL
  static void set(String key, dynamic data, {Duration? ttl}) {
    _cache[key] = CacheEntry(
      data: data,
      expiry: DateTime.now().add(ttl ?? _defaultTtl),
    );
  }

  /// Clear specific cache entry
  static void remove(String key) {
    _cache.remove(key);
  }

  /// Clear all cache entries
  static void clear() {
    _cache.clear();
  }

  /// Clear expired entries
  static void clearExpired() {
    final now = DateTime.now();
    _cache.removeWhere((key, entry) => now.isAfter(entry.expiry));
  }
}

class CacheEntry {
  final dynamic data;
  final DateTime expiry;

  CacheEntry({required this.data, required this.expiry});
}
