import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../utils/logger.dart';

/// Lazy loading manager for heavy components and data
class LazyLoader {
  static final LazyLoader _instance = LazyLoader._internal();
  factory LazyLoader() => _instance;
  LazyLoader._internal();

  final Map<String, dynamic> _loadedComponents = {};
  final Map<String, Future<dynamic>> _loadingFutures = {};
  final Set<String> _preloadedComponents = {};

  /// Load component lazily
  Future<T> loadComponent<T>(
    String key,
    Future<T> Function() loader, {
    bool cache = true,
  }) async {
    try {
      // Return cached component if available
      if (cache && _loadedComponents.containsKey(key)) {
        Logger.debug('Returning cached component: $key');
        return _loadedComponents[key] as T;
      }

      // Return existing loading future if in progress
      if (_loadingFutures.containsKey(key)) {
        Logger.debug('Waiting for existing load: $key');
        return await _loadingFutures[key] as T;
      }

      // Start loading
      Logger.debug('Starting lazy load: $key');
      final future = loader();
      _loadingFutures[key] = future;

      final result = await future;

      // Cache result if requested
      if (cache) {
        _loadedComponents[key] = result;
      }

      // Clean up loading future
      _loadingFutures.remove(key);

      Logger.debug('Completed lazy load: $key');
      return result;
    } catch (e) {
      _loadingFutures.remove(key);
      Logger.error('Failed to lazy load component: $key', error: e);
      rethrow;
    }
  }

  /// Preload component in background
  void preloadComponent<T>(
    String key,
    Future<T> Function() loader, {
    bool cache = true,
  }) {
    if (_preloadedComponents.contains(key) || _loadedComponents.containsKey(key)) {
      return;
    }

    _preloadedComponents.add(key);
    Logger.debug('Preloading component: $key');

    loadComponent(key, loader, cache: cache).catchError((error) {
      Logger.error('Failed to preload component: $key', error: error);
      _preloadedComponents.remove(key);
    });
  }

  /// Check if component is loaded
  bool isLoaded(String key) {
    return _loadedComponents.containsKey(key);
  }

  /// Check if component is loading
  bool isLoading(String key) {
    return _loadingFutures.containsKey(key);
  }

  /// Unload component from cache
  void unloadComponent(String key) {
    _loadedComponents.remove(key);
    _preloadedComponents.remove(key);
    Logger.debug('Unloaded component: $key');
  }

  /// Clear all loaded components
  void clearAll() {
    _loadedComponents.clear();
    _preloadedComponents.clear();
    Logger.info('Cleared all lazy loaded components');
  }

  /// Get cache info
  LazyLoadInfo getInfo() {
    return LazyLoadInfo(
      loadedCount: _loadedComponents.length,
      loadingCount: _loadingFutures.length,
      preloadedCount: _preloadedComponents.length,
    );
  }
}

/// Lazy loading widget wrapper
class LazyWidget extends StatefulWidget {
  final String loadKey;
  final Future<Widget> Function() loader;
  final Widget? placeholder;
  final Widget? errorWidget;
  final bool preload;
  final bool cache;

  const LazyWidget({
    super.key,
    required this.loadKey,
    required this.loader,
    this.placeholder,
    this.errorWidget,
    this.preload = false,
    this.cache = true,
  });

  @override
  State<LazyWidget> createState() => _LazyWidgetState();
}

class _LazyWidgetState extends State<LazyWidget> {
  final LazyLoader _lazyLoader = LazyLoader();
  Widget? _loadedWidget;
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    
    if (widget.preload) {
      _preloadWidget();
    }
  }

  void _preloadWidget() {
    _lazyLoader.preloadComponent(
      widget.loadKey,
      widget.loader,
      cache: widget.cache,
    );
  }

  Future<void> _loadWidget() async {
    if (_isLoading || _loadedWidget != null) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final widget = await _lazyLoader.loadComponent(
        this.widget.loadKey,
        this.widget.loader,
        cache: this.widget.cache,
      );

      if (mounted) {
        setState(() {
          _loadedWidget = widget;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Check if already loaded
    if (_loadedWidget != null) {
      return _loadedWidget!;
    }

    // Check if there's an error
    if (_error != null) {
      return widget.errorWidget ?? 
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error, color: Colors.red),
                const SizedBox(height: 8),
                Text('Failed to load: $_error'),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _error = null;
                    });
                    _loadWidget();
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
    }

    // Start loading if not already started
    if (!_isLoading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadWidget();
      });
    }

    // Show loading placeholder
    return widget.placeholder ?? 
        const Center(
          child: CircularProgressIndicator(),
        );
  }
}

/// Lazy list view for large datasets
class LazyListView extends StatefulWidget {
  final int itemCount;
  final Widget Function(BuildContext context, int index) itemBuilder;
  final Future<List<dynamic>> Function(int offset, int limit) dataLoader;
  final int pageSize;
  final Widget? loadingWidget;
  final Widget? errorWidget;
  final ScrollController? controller;

  const LazyListView({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    required this.dataLoader,
    this.pageSize = 20,
    this.loadingWidget,
    this.errorWidget,
    this.controller,
  });

  @override
  State<LazyListView> createState() => _LazyListViewState();
}

class _LazyListViewState extends State<LazyListView> {
  late ScrollController _scrollController;
  final List<dynamic> _loadedItems = [];
  bool _isLoading = false;
  bool _hasMore = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _scrollController = widget.controller ?? ScrollController();
    _scrollController.addListener(_onScroll);
    _loadInitialData();
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _scrollController.dispose();
    }
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= 
        _scrollController.position.maxScrollExtent - 200) {
      _loadMoreData();
    }
  }

  Future<void> _loadInitialData() async {
    await _loadMoreData();
  }

  Future<void> _loadMoreData() async {
    if (_isLoading || !_hasMore) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final newItems = await widget.dataLoader(
        _loadedItems.length,
        widget.pageSize,
      );

      if (mounted) {
        setState(() {
          _loadedItems.addAll(newItems);
          _hasMore = newItems.length == widget.pageSize;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null && _loadedItems.isEmpty) {
      return widget.errorWidget ?? 
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error, color: Colors.red),
                const SizedBox(height: 8),
                Text('Failed to load data: $_error'),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _error = null;
                    });
                    _loadInitialData();
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
    }

    return ListView.builder(
      controller: _scrollController,
      itemCount: _loadedItems.length + (_hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index < _loadedItems.length) {
          return widget.itemBuilder(context, index);
        } else {
          // Loading indicator at the end
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: widget.loadingWidget ?? 
                const Center(child: CircularProgressIndicator()),
          );
        }
      },
    );
  }
}

/// Provider for lazy loader
final lazyLoaderProvider = Provider<LazyLoader>((ref) {
  return LazyLoader();
});

/// Lazy loading info
class LazyLoadInfo {
  final int loadedCount;
  final int loadingCount;
  final int preloadedCount;

  const LazyLoadInfo({
    required this.loadedCount,
    required this.loadingCount,
    required this.preloadedCount,
  });

  @override
  String toString() {
    return 'LazyLoadInfo(loaded: $loadedCount, loading: $loadingCount, preloaded: $preloadedCount)';
  }
}

/// Lazy image widget with caching
class LazyImage extends ConsumerWidget {
  final String imageUrl;
  final String? cacheKey;
  final Widget? placeholder;
  final Widget? errorWidget;
  final BoxFit? fit;
  final double? width;
  final double? height;

  const LazyImage({
    super.key,
    required this.imageUrl,
    this.cacheKey,
    this.placeholder,
    this.errorWidget,
    this.fit,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = cacheKey ?? imageUrl;
    
    return LazyWidget(
      loadKey: 'image_$key',
      loader: () async {
        // In a real implementation, you would load the image from network
        // and cache it using the CacheManager
        return Image.network(
          imageUrl,
          fit: fit,
          width: width,
          height: height,
          errorBuilder: (context, error, stackTrace) {
            return errorWidget ?? 
                const Icon(Icons.broken_image, color: Colors.grey);
          },
        );
      },
      placeholder: placeholder ?? 
          Container(
            width: width,
            height: height,
            color: Colors.grey[200],
            child: const Center(
              child: CircularProgressIndicator(),
            ),
          ),
      errorWidget: errorWidget,
    );
  }
}