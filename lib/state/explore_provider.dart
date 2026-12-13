// lib/state/explore_provider.dart

import 'package:flutter/foundation.dart';
import '../services/video/explore_service.dart';
import '../services/video/download_manager.dart';
import '../ui/pages/search_page/explore_video.dart';

class ExploreProvider extends ChangeNotifier {
  final ExploreService _service = ExploreService();
  final DownloadManager _downloadManager = DownloadManager.instance;

  List<ExploreVideo> _videos = [];
  bool _isLoading = false;
  String? _error;

  final Map<String, bool> _followOverrides = {};

  List<ExploreVideo> get videos => _videos;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<Map<String, dynamic>> get videoMaps {
    final maps = _videos.map((e) => e.toVideoMap()).toList();
    debugPrint('[ExploreProvider.videoMaps] generated ${maps.length} maps');
    return maps;
  }

  bool isFollowed(ExploreVideo video) {
    final override = _followOverrides[video.owner.id];
    final result = override ?? video.owner.isFollowed;
    debugPrint('[ExploreProvider.isFollowed] owner=${video.owner.id} '
        'override=$override server=${video.owner.isFollowed} result=$result');
    return result;
  }

  Future<void> loadInitial() async {
    _videos = await _service.loadCache();
    debugPrint('[ExploreProvider.loadInitial] loaded ${_videos.length} from cache');
    notifyListeners();
    refresh();
  }

  Future<void> refresh() async {
    if (_isLoading) return;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      debugPrint('[ExploreProvider.refresh] fetching...');
      final result = await _service.fetchExplore(limit: 20);
      _videos = result;

      debugPrint('[ExploreProvider.refresh] got ${result.length} videos:');
      for (final v in result) {
        debugPrint('  → ${v.id} owner=${v.owner.username} '
            'isFollowed=${v.owner.isFollowed}');
      }

      _followOverrides.removeWhere(
        (ownerId, _) => result.every((v) => v.owner.id != ownerId),
      );

      await _service.saveCache(result);
    } catch (e) {
      debugPrint('[ExploreProvider.refresh] ERROR: $e');
      if (_videos.isEmpty) {
        _error = e.toString().replaceFirst('Exception: ', '');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setFollowState(String ownerId, bool isFollowed) {
    if (ownerId.trim().isEmpty) return;
    debugPrint('[ExploreProvider.setFollowState] owner=$ownerId value=$isFollowed');
    _followOverrides[ownerId] = isFollowed;
    notifyListeners();
  }

  Future<void> ensureDownloaded(int index) async {
    if (index < 0 || index >= _videos.length) return;
    final url = _videos[index].videoUrl;
    if (url.isEmpty) return;
    final existing = await _downloadManager.findCompletedFile(url);
    if (existing != null) return;
    _downloadManager.download(url);
  }

  Future<void> clear() async {
    _videos = [];
    _error = null;
    _followOverrides.clear();
    await _service.clearCache();
    notifyListeners();
  }
}