import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:video_player/video_player.dart';

enum VideoSupportStatus { unknown, checking, supported, unsupported }

class CachedVideoItem {
  final AssetEntity asset;
  final File file;
  const CachedVideoItem({required this.asset, required this.file});
}

class VideoGallerySession extends ChangeNotifier {
  VideoGallerySession._();
  static final VideoGallerySession instance = VideoGallerySession._();
  static const Duration probeTimeout = Duration(seconds: 10);
  static const int maxDurationSeconds = 30;
  static const int initialBatchSize = 20;
  static const int nextBatchSize = 10;
  static const int scanSize = 40;
  static const PermissionRequestOption _permOption = PermissionRequestOption(
    androidPermission: AndroidPermission(
      type: RequestType.common, // foto + video
      mediaLocation: false,
    ),
  );
  static final FilterOptionGroup _filter = FilterOptionGroup(
    videoOption: const FilterOption(
      durationConstraint: DurationConstraint(
        max: Duration(seconds: maxDurationSeconds),
      ),
    ),
    orders: [
      const OrderOption(type: OrderOptionType.createDate, asc: false),
    ],
  );
  final Map<String, VideoSupportStatus> _supportStatus = {};
  final Map<String, File> _cachedVideos = {};
  final List<CachedVideoItem> _items = [];
  final List<AssetEntity> _pending = [];
  Directory? _sessionDirectory;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  bool _isInitialized = false;
  bool _allFetched = false;
  bool _permissionOk = false;
  bool _hasAlbum = false;
  int _nextPage = 0;
  List<CachedVideoItem> get items => List.unmodifiable(_items);
  bool get isLoadingMore => _isLoadingMore;
  bool get isInitialized => _isInitialized;
  bool get hasMore => _hasMore;
  bool get permissionGranted => _permissionOk;

  VideoSupportStatus supportStatusOf(String assetId) {
    return _supportStatus[assetId] ?? VideoSupportStatus.unknown;
  }

  Future<Directory> get sessionDirectory async {
    if (_sessionDirectory != null) return _sessionDirectory!;
    final tempDir = await getTemporaryDirectory();
    final sessionDir = Directory('${tempDir.path}/video_gallery_session');
    if (!await sessionDir.exists()) {
      await sessionDir.create(recursive: true);
    }
    _sessionDirectory = sessionDir;
    return sessionDir;
  }

  void _resetState() {
    _sessionDirectory = null;
    _cachedVideos.clear();
    _items.clear();
    _pending.clear();
    _supportStatus.clear();
    _isLoadingMore = false;
    _hasMore = true;
    _isInitialized = false;
    _allFetched = false;
    _permissionOk = false;
    _hasAlbum = false;
    _nextPage = 0;
  }

  Future<void> clearOldSession() async {
    try {
      final tempDir = await getTemporaryDirectory();
      final oldSession = Directory('${tempDir.path}/video_gallery_session');
      if (await oldSession.exists()) {
        await oldSession.delete(recursive: true);
      }
    } catch (e) {
      debugPrint('VideoGallerySession cleanup error: $e');
    }
    _resetState();
  }

  Future<void> preloadInitial() async {
    if (_isInitialized) return;
    if (_isLoadingMore) return;
    await _loadBatch(targetCount: initialBatchSize);
    _isInitialized = _permissionOk && _hasAlbum;
    notifyListeners();
  }

  Future<void> retryIfNeeded() async {
    if (_isInitialized || _isLoadingMore) return;
    await preloadInitial();
  }

  Future<void> loadNextBatch() async {
    if (_isLoadingMore || !_hasMore) return;
    await _loadBatch(targetCount: nextBatchSize);
    notifyListeners();
  }

  Future<void> _loadBatch({required int targetCount}) async {
    if (_isLoadingMore) return;
    _isLoadingMore = true;
    notifyListeners();
    try {
      final permission = await PhotoManager.requestPermissionExtend(
        requestOption: _permOption,
      );
      debugPrint('PERMISSION: $permission ' '(isAuth=${permission.isAuth}, hasAccess=${permission.hasAccess})');
      _permissionOk = permission.isAuth || permission.hasAccess;
      if (!_permissionOk) {
        return;
      }
      final albums = await PhotoManager.getAssetPathList(
        type: RequestType.video,
        onlyAll: true,
        filterOption: _filter,
      );
      debugPrint('ALBUMS: ${albums.length}');
      if (albums.isEmpty) {
        _hasAlbum = false;
        return;
      }
      _hasAlbum = true;
      final album = albums.first;
      int added = 0;
      while (added < targetCount) {
        if (_pending.isEmpty) {
          if (_allFetched) break;
          final assets = await album.getAssetListPaged(
            page: _nextPage,
            size: scanSize,
          );
          debugPrint('ASSETS page=$_nextPage count=${assets.length}');
          _nextPage++;
          if (assets.length < scanSize) _allFetched = true;
          _pending.addAll(assets);
          if (_pending.isEmpty) break;
        }
        final asset = _pending.removeAt(0);
        debugPrint('SCAN ${asset.relativePath} | ${asset.duration}s | ' '${asset.title}');
        if (asset.duration > maxDurationSeconds) continue;
        if (_cachedVideos.containsKey(asset.id)) continue;

        final file = await _copyAssetToSession(asset);
        if (file == null) {
          debugPrint('SKIP (originFile null): ${asset.title}');
          continue;
        }
        _cachedVideos[asset.id] = file;
        _items.add(CachedVideoItem(asset: asset, file: file));
        _supportStatus[asset.id] = VideoSupportStatus.unknown;
        added++;
      }

      _hasMore = _pending.isNotEmpty || !_allFetched;
    } catch (e, st) {
      debugPrint('VideoGallerySession loadBatch error: $e\n$st');
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<File?> _copyAssetToSession(AssetEntity asset) async {
    try {
      final sourceFile = await asset.originFile;
      if (sourceFile == null) return null;
      final sessionDir = await sessionDirectory;
      final fileName =
          '${DateTime.now().microsecondsSinceEpoch}_${_safeFileName(sourceFile.path)}';
      final destination = File('${sessionDir.path}/$fileName');
      return await sourceFile.copy(destination.path);
    } catch (e) {
      debugPrint('VideoGallerySession copy error: $e');
      return null;
    }
  }

  Future<void> probeSupport(CachedVideoItem item) async {
    final id = item.asset.id;
    final current = _supportStatus[id];
    if (current == VideoSupportStatus.checking ||
        current == VideoSupportStatus.supported ||
        current == VideoSupportStatus.unsupported) {
      return;
    }
    _supportStatus[id] = VideoSupportStatus.checking;
    notifyListeners();
    VideoPlayerController? controller;
    try {
      controller = VideoPlayerController.file(item.file);
      await controller.initialize().timeout(probeTimeout);
      _supportStatus[id] = VideoSupportStatus.supported;
    } catch (e) {
      debugPrint('VideoGallerySession probe unsupported [$id]: $e');
      _supportStatus[id] = VideoSupportStatus.unsupported;
    } finally {
      try {
        await controller?.dispose();
      } catch (_) {}
      notifyListeners();
    }
  }

  Future<void> clearSession() async {
    try {
      if (_sessionDirectory != null && await _sessionDirectory!.exists()) {
        await _sessionDirectory!.delete(recursive: true);
      }
    } catch (e) {
      debugPrint('VideoGallerySession clear error: $e');
    }
    _resetState();
    notifyListeners();
  }

  String _safeFileName(String path) {
    final originalName = path.split('/').last;
    return originalName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
  }
}