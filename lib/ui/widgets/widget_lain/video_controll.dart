import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_pool/video_pool.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../../services/video/video_cache_helper.dart';

class VideoPlayerWidget extends StatefulWidget {
  final Widget Function(BuildContext context, int index, VideoSource source)? itemBuilder;
  final ValueChanged<int>? onIndexChanged;
  final List<VideoSource> sources;
  final List<String> videoIds;
  final int initialIndex;
  final int feedVersion;

  const VideoPlayerWidget({
    super.key,
    required this.sources,
    required this.videoIds,
    this.feedVersion = 0,
    this.initialIndex = 0,
    this.onIndexChanged,
    this.itemBuilder,
  });

  @override
  State<VideoPlayerWidget> createState() => VideoPlayerWidgetState();
}

class VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  StreamSubscription<List<ConnectivityResult>>? _connSub;
  final Map<int, String> _localPathCache = {};
  FilePreloadManager? _cacheManager;
  bool _cacheReady = false;
  bool _isOffline = false;
  bool _isActive = true;

  @override
  void initState() {
    super.initState();
    _initConnectivity();
    _initCache();
  }

  @override
  void didUpdateWidget(covariant VideoPlayerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.feedVersion != widget.feedVersion) {
      // Refresh sungguhan / ganti tab: cache path lokal lama sudah tidak relevan.
      _localPathCache.clear();
      _scanCachedVideos();
    } else if (widget.videoIds.length > oldWidget.videoIds.length) {
      // loadMore: cukup scan video yang baru ditambahkan, jangan sentuh yang lama.
      _scanCachedVideos();
    }
    // Kalau feedVersion sama & panjang videoIds sama (like/follow/setCurrentIndex),
    // sengaja tidak melakukan apa-apa di sini.
  }

  void _initConnectivity() {
    Connectivity().checkConnectivity().then((results) {
      if (!mounted) return;
      final offline = results.contains(ConnectivityResult.none);
      setState(() => _isOffline = offline);
    });
    _connSub = Connectivity().onConnectivityChanged.listen((results) {
      if (!mounted) return;
      final offline = results.contains(ConnectivityResult.none);
      if (offline != _isOffline) {
        setState(() => _isOffline = offline);
        if (!offline) {
          _scanCachedVideos();
        }
      }
    });
  }

  Future<void> _initCache() async {
    if (kIsWeb) {
      if (mounted) setState(() => _cacheReady = true);
      return;
    }
    try {
      final cacheDir = await getTemporaryDirectory();
      final manager = FilePreloadManager(
        cacheDirectory: '${cacheDir.path}/video_pool_cache',
      );
      await manager.loadManifest();
      if (!mounted) {
        manager.dispose();
        return;
      }
      setState(() {
        _cacheManager = manager;
        _cacheReady = true;
      });
      await _scanCachedVideos();
    } catch (e) {
      debugPrint('FilePreloadManager init error: $e');
      if (mounted) setState(() => _cacheReady = true);
    }
  }

  Future<void> _scanCachedVideos() async {
    for (int i = 0; i < widget.videoIds.length; i++) {
      if (_localPathCache.containsKey(i)) continue; // sudah pernah discan, skip
      final path = await VideoCacheHelper.getCachedVideoPath(widget.videoIds[i]);
      if (path != null && mounted) {
        _localPathCache[i] = path;
      }
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _connSub?.cancel();
    _cacheManager?.dispose();
    super.dispose();
  }

  void pauseAllVideos() {
    if (!mounted || !_isActive) return;
    setState(() => _isActive = false);
  }

  void playCurrentVideo() {
    if (!mounted || _isActive) return;
    setState(() => _isActive = true);
  }

  VideoSource? _resolveSource(int index) {
    if (index < 0 || index >= widget.sources.length) return null;
    final localPath = _localPathCache[index];
    if (localPath != null) {
      return VideoSource(
        url: localPath,
        type: VideoSourceType.file,
      );
    }
    if (_isOffline) return null;
    return widget.sources[index];
  }

  @override
  Widget build(BuildContext context) {
    if (widget.sources.isEmpty) return const SizedBox.shrink();
    if (!_cacheReady) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }
    if (!_isActive) {
      return const ColoredBox(color: Colors.black);
    }

    return VideoPoolScope(
      // Key ini yang membuat pool benar-benar direset HANYA saat feedVersion berubah
      // (refresh/ganti tab), bukan setiap like/follow/swipe.
      key: ValueKey<int>(widget.feedVersion),
      config: const VideoPoolConfig(
        maxConcurrent: 3,
        preloadCount: 2, // harus < maxConcurrent (minimal 1 slot untuk player utama)
        visibilityPlayThreshold: 0.6,
        visibilityPauseThreshold: 0.4,
        logLevel: LogLevel.warning,
      ),
      adapterFactory: (_) {
        final adapter = MediaKitAdapter();
        adapter.setLooping(true).catchError((e) {
          debugPrint('MediaKitAdapter.setLooping error: $e');
        });
        return adapter;
      },
      filePreloadManager: _cacheManager,
      sourceResolver: _resolveSource,
      child: VideoFeedView(
        sources: widget.sources,
        initialPage: widget.initialIndex,
        scrollDirection: Axis.vertical,
        onPageChanged: widget.onIndexChanged,
        itemBuilder: widget.itemBuilder,
      ),
    );
  }
}