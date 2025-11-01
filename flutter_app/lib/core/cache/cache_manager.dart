import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/logger.dart';

/// Comprehensive cache manager for API responses, images, and data
class CacheManager {
  static final CacheManager _instance = CacheManager._internal();
  factory CacheManager() => _instance;
  CacheManager._internal();

  SharedPreferences? _prefs;
  Directory? _cacheDir;
  final Map<String, CacheEntry> _memoryCache = {};
  Timer? _cleanupTimer;
  bool _isInitialized = false;

  // Cache configuration
  static const Duration _defaultTtl = Duration(hours: 24);
  static const Duration _apiCacheTtl = Duration(minutes: 30);
  static const Duration _imageCacheTtl = Duration(days: 7);
  static const int _maxMemoryCacheSize = 50; // Max items in memory cache
  static const int _maxDiskCacheSize = 100 * 1024 * 1024; // 100MB

  /// Initialize cache manager
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      Logger.info('Initializing cache manager');
      
      _prefs = await SharedPreferences.getInstance();
      _cacheDir = await getTemporaryDirectory();
      
      // Create cache subdirectories
      await _createCacheDirectories();
      
      // Start periodic cleanup
      _startPeriodicCleanup();
      
      _isInitialized = true;
      Logger.info('Cache manager initialized');
    } catch (e) {
      Logger.error('Failed to initialize cache manager', error: e);
      rethrow;
    }
  }

  /// Create cache subdirectories
  Future<void> _createCacheDirectories() async {
    if (_cacheDir == null) return;

    final directories = [
      'api_responses',
      'images',
      'audio_cache',
      'session_data',
    ];

    for (final dir in directories) {
      final directory = Directory('${_cacheDir!.path}/$dir');
      if (!await directory.exists()) {
        await directory.create(recursive: true);
        Logger.debug('Created cache directory: $dir');
      }
    }
  }

  /// Start periodic cleanup of expired cache entries
  void _startPeriodicCleanup() {
    _cleanupTimer?.cancel();
    _cleanupTimer = Timer.periodic(
      const Duration(hours: 1),
      (_) => _performCleanup(),
    );
  }

  /// Cache API response
  Future<void> cacheApiResponse(
    String key,
    Map<String, dynamic> data, {
    Duration? ttl,
  }) async {
    await _cacheData(
      'api_responses',
      key,
      data,
      ttl ?? _apiCacheTtl,
    );
  }

  /// Get cached API response
  Future<Map<String, dynamic>?> getCachedApiResponse(String key) async {
    return await _getCachedData('api_responses', key);
  }

  /// Cache image data
  Future<void> cacheImage(
    String key,
    Uint8List imageData, {
    Duration? ttl,
  }) async {
    try {
      if (_cacheDir == null) return;

      final file = File('${_cacheDir!.path}/images/$key');
      await file.writeAsBytes(imageData);

      // Store metadata
      final metadata = CacheEntry(
        key: key,
        timestamp: DateTime.now(),
        ttl: ttl ?? _imageCacheTtl,
        size: imageData.length,
      );

      await _storeCacheMetadata('images', key, metadata);
      Logger.debug('Cached image: $key (${imageData.length} bytes)');
    } catch (e) {
      Logger.error('Failed to cache image: $key', error: e);
    }
  }

  /// Get cached image
  Future<Uint8List?> getCachedImage(String key) async {
    try {
      if (_cacheDir == null) return null;

      final metadata = await _getCacheMetadata('images', key);
      if (metadata == null || metadata.isExpired) {
        await _removeCacheEntry('images', key);
        return null;
      }

      final file = File('${_cacheDir!.path}/images/$key');
      if (await file.exists()) {
        final data = await file.readAsBytes();
        Logger.debug('Retrieved cached image: $key (${data.length} bytes)');
        return data;
      }
    } catch (e) {
      Logger.error('Failed to get cached image: $key', error: e);
    }
    return null;
  }

  /// Cache session data
  Future<void> cacheSessionData(
    String sessionId,
    Map<String, dynamic> data, {
    Duration? ttl,
  }) async {
    await _cacheData(
      'session_data',
      sessionId,
      data,
      ttl ?? _defaultTtl,
    );
  }

  /// Get cached session data
  Future<Map<String, dynamic>?> getCachedSessionData(String sessionId) async {
    return await _getCachedData('session_data', sessionId);
  }

  /// Generic cache data method
  Future<void> _cacheData(
    String category,
    String key,
    Map<String, dynamic> data,
    Duration ttl,
  ) async {
    try {
      if (_cacheDir == null) return;

      // Store in memory cache first
      final entry = CacheEntry(
        key: key,
        data: data,
        timestamp: DateTime.now(),
        ttl: ttl,
        size: _calculateDataSize(data),
      );

      _memoryCache[key] = entry;
      _trimMemoryCache();

      // Store on disk
      final file = File('${_cacheDir!.path}/$category/$key.json');
      await file.writeAsString(jsonEncode(data));

      // Store metadata
      await _storeCacheMetadata(category, key, entry);

      Logger.debug('Cached data: $category/$key (${entry.size} bytes)');
    } catch (e) {
      Logger.error('Failed to cache data: $category/$key', error: e);
    }
  }

  /// Generic get cached data method
  Future<Map<String, dynamic>?> _getCachedData(
    String category,
    String key,
  ) async {
    try {
      // Check memory cache first
      final memoryEntry = _memoryCache[key];
      if (memoryEntry != null && !memoryEntry.isExpired) {
        Logger.debug('Retrieved from memory cache: $category/$key');
        return memoryEntry.data;
      }

      // Check disk cache
      final metadata = await _getCacheMetadata(category, key);
      if (metadata == null || metadata.isExpired) {
        await _removeCacheEntry(category, key);
        return null;
      }

      if (_cacheDir == null) return null;

      final file = File('${_cacheDir!.path}/$category/$key.json');
      if (await file.exists()) {
        final content = await file.readAsString();
        final data = jsonDecode(content) as Map<String, dynamic>;

        // Store in memory cache for faster access
        _memoryCache[key] = CacheEntry(
          key: key,
          data: data,
          timestamp: metadata.timestamp,
          ttl: metadata.ttl,
          size: metadata.size,
        );

        Logger.debug('Retrieved from disk cache: $category/$key');
        return data;
      }
    } catch (e) {
      Logger.error('Failed to get cached data: $category/$key', error: e);
    }
    return null;
  }

  /// Store cache metadata
  Future<void> _storeCacheMetadata(
    String category,
    String key,
    CacheEntry entry,
  ) async {
    if (_prefs == null) return;

    final metadataKey = 'cache_${category}_$key';
    final metadata = {
      'timestamp': entry.timestamp.millisecondsSinceEpoch,
      'ttl': entry.ttl.inMilliseconds,
      'size': entry.size,
    };

    await _prefs!.setString(metadataKey, jsonEncode(metadata));
  }

  /// Get cache metadata
  Future<CacheEntry?> _getCacheMetadata(String category, String key) async {
    if (_prefs == null) return null;

    final metadataKey = 'cache_${category}_$key';
    final metadataJson = _prefs!.getString(metadataKey);
    
    if (metadataJson == null) return null;

    try {
      final metadata = jsonDecode(metadataJson) as Map<String, dynamic>;
      return CacheEntry(
        key: key,
        timestamp: DateTime.fromMillisecondsSinceEpoch(metadata['timestamp']),
        ttl: Duration(milliseconds: metadata['ttl']),
        size: metadata['size'],
      );
    } catch (e) {
      Logger.error('Failed to parse cache metadata: $metadataKey', error: e);
      return null;
    }
  }

  /// Remove cache entry
  Future<void> _removeCacheEntry(String category, String key) async {
    try {
      // Remove from memory cache
      _memoryCache.remove(key);

      // Remove from disk
      if (_cacheDir != null) {
        final file = File('${_cacheDir!.path}/$category/$key.json');
        if (await file.exists()) {
          await file.delete();
        }

        // Also try to remove image files
        final imageFile = File('${_cacheDir!.path}/$category/$key');
        if (await imageFile.exists()) {
          await imageFile.delete();
        }
      }

      // Remove metadata
      if (_prefs != null) {
        final metadataKey = 'cache_${category}_$key';
        await _prefs!.remove(metadataKey);
      }

      Logger.debug('Removed cache entry: $category/$key');
    } catch (e) {
      Logger.error('Failed to remove cache entry: $category/$key', error: e);
    }
  }

  /// Trim memory cache to max size
  void _trimMemoryCache() {
    if (_memoryCache.length <= _maxMemoryCacheSize) return;

    // Sort by timestamp (oldest first)
    final entries = _memoryCache.entries.toList()
      ..sort((a, b) => a.value.timestamp.compareTo(b.value.timestamp));

    // Remove oldest entries
    final toRemove = entries.length - _maxMemoryCacheSize;
    for (int i = 0; i < toRemove; i++) {
      _memoryCache.remove(entries[i].key);
    }

    Logger.debug('Trimmed memory cache, removed $toRemove entries');
  }

  /// Perform cleanup of expired entries
  Future<void> _performCleanup() async {
    try {
      Logger.info('Starting cache cleanup');
      
      int removedCount = 0;
      final categories = ['api_responses', 'images', 'audio_cache', 'session_data'];

      for (final category in categories) {
        removedCount += await _cleanupCategory(category);
      }

      // Clean up memory cache
      final expiredKeys = _memoryCache.entries
          .where((entry) => entry.value.isExpired)
          .map((entry) => entry.key)
          .toList();

      for (final key in expiredKeys) {
        _memoryCache.remove(key);
      }

      Logger.info('Cache cleanup completed, removed $removedCount entries');
    } catch (e) {
      Logger.error('Failed to perform cache cleanup', error: e);
    }
  }

  /// Clean up specific category
  Future<int> _cleanupCategory(String category) async {
    if (_prefs == null || _cacheDir == null) return 0;

    int removedCount = 0;
    final keys = _prefs!.getKeys()
        .where((key) => key.startsWith('cache_${category}_'))
        .toList();

    for (final metadataKey in keys) {
      final key = metadataKey.replaceFirst('cache_${category}_', '');
      final metadata = await _getCacheMetadata(category, key);

      if (metadata == null || metadata.isExpired) {
        await _removeCacheEntry(category, key);
        removedCount++;
      }
    }

    return removedCount;
  }

  /// Get cache size information
  Future<CacheInfo> getCacheInfo() async {
    try {
      if (_cacheDir == null) {
        return const CacheInfo(totalSize: 0, entryCount: 0);
      }

      int totalSize = 0;
      int entryCount = 0;

      final categories = ['api_responses', 'images', 'audio_cache', 'session_data'];
      
      for (final category in categories) {
        final dir = Directory('${_cacheDir!.path}/$category');
        if (await dir.exists()) {
          await for (final entity in dir.list()) {
            if (entity is File) {
              final stat = await entity.stat();
              totalSize += stat.size;
              entryCount++;
            }
          }
        }
      }

      return CacheInfo(totalSize: totalSize, entryCount: entryCount);
    } catch (e) {
      Logger.error('Failed to get cache info', error: e);
      return const CacheInfo(totalSize: 0, entryCount: 0);
    }
  }

  /// Clear all cache
  Future<void> clearAll() async {
    try {
      Logger.info('Clearing all cache');

      // Clear memory cache
      _memoryCache.clear();

      // Clear disk cache
      if (_cacheDir != null) {
        final categories = ['api_responses', 'images', 'audio_cache', 'session_data'];
        
        for (final category in categories) {
          final dir = Directory('${_cacheDir!.path}/$category');
          if (await dir.exists()) {
            await dir.delete(recursive: true);
            await dir.create();
          }
        }
      }

      // Clear metadata
      if (_prefs != null) {
        final keys = _prefs!.getKeys()
            .where((key) => key.startsWith('cache_'))
            .toList();
        
        for (final key in keys) {
          await _prefs!.remove(key);
        }
      }

      Logger.info('All cache cleared');
    } catch (e) {
      Logger.error('Failed to clear cache', error: e);
    }
  }

  /// Calculate approximate data size
  int _calculateDataSize(Map<String, dynamic> data) {
    try {
      return utf8.encode(jsonEncode(data)).length;
    } catch (e) {
      return 0;
    }
  }

  /// Dispose cache manager
  void dispose() {
    Logger.info('Disposing cache manager');
    _cleanupTimer?.cancel();
    _memoryCache.clear();
    _isInitialized = false;
  }
}

/// Cache entry model
class CacheEntry {
  final String key;
  final Map<String, dynamic>? data;
  final DateTime timestamp;
  final Duration ttl;
  final int size;

  const CacheEntry({
    required this.key,
    this.data,
    required this.timestamp,
    required this.ttl,
    required this.size,
  });

  bool get isExpired {
    return DateTime.now().isAfter(timestamp.add(ttl));
  }

  @override
  String toString() {
    return 'CacheEntry(key: $key, timestamp: $timestamp, ttl: $ttl, size: $size, expired: $isExpired)';
  }
}

/// Cache information
class CacheInfo {
  final int totalSize;
  final int entryCount;

  const CacheInfo({
    required this.totalSize,
    required this.entryCount,
  });

  String get formattedSize {
    if (totalSize < 1024) return '${totalSize}B';
    if (totalSize < 1024 * 1024) return '${(totalSize / 1024).toStringAsFixed(1)}KB';
    return '${(totalSize / (1024 * 1024)).toStringAsFixed(1)}MB';
  }

  @override
  String toString() {
    return 'CacheInfo(size: $formattedSize, entries: $entryCount)';
  }
}