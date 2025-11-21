import 'package:hive_flutter/hive_flutter.dart';

/// API response cache with TTL support
class ApiCache {
  static const String _boxName = 'api_cache';

  Future<Box> _getBox() async {
    if (!Hive.isBoxOpen(_boxName)) {
      return await Hive.openBox(_boxName);
    }
    return Hive.box(_boxName);
  }

  /// Get cached data if not expired
  Future<Map<String, dynamic>?> get(String key, {Duration? ttl}) async {
    final box = await _getBox();
    final data = box.get(key);

    if (data == null) return null;

    final cachedData = data as Map;
    final timestamp = cachedData['timestamp'] as int;
    final now = DateTime.now().millisecondsSinceEpoch;

    // Check if expired
    if (ttl != null && now - timestamp > ttl.inMilliseconds) {
      await box.delete(key);
      return null;
    }

    return Map<String, dynamic>.from(cachedData['data'] as Map);
  }

  /// Cache data with timestamp
  Future<void> put(String key, Map<String, dynamic> data) async {
    final box = await _getBox();
    await box.put(key, {
      'timestamp': DateTime.now().millisecondsSinceEpoch,
      'data': data,
    });
  }

  /// Clear all cache
  Future<void> clear() async {
    final box = await _getBox();
    await box.clear();
  }

  /// Delete specific cache entry
  Future<void> delete(String key) async {
    final box = await _getBox();
    await box.delete(key);
  }
}
