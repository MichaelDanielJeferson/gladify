import 'package:flutter/foundation.dart';
import '../services/search/search_video_service.dart';

class PopularVideoProvider extends ChangeNotifier {
  PopularVideoProvider({SearchVideoService? service})
      : _service = service ?? SearchVideoService();

  final SearchVideoService _service;

  String? _tag;
  List<Map<String, dynamic>> _videos = const [];
  bool _isLoading = false;
  String? _error;
  int _page = 1;
  int _totalPages = 0;
  bool _hasMore = false;

  String? get tag => _tag;
  List<Map<String, dynamic>> get videos => List.unmodifiable(_videos);
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasMore => _hasMore;

  Future<void> loadFirst(String tag, {bool force = false}) async {
    final clean = tag.trim();
    if (clean.isEmpty) return;

    if (!force && _tag == clean && _videos.isNotEmpty) {
      return;
    }

    _tag = clean;
    _videos = const [];
    _error = null;
    _page = 1;
    _totalPages = 0;
    _hasMore = false;
    _isLoading = true;
    notifyListeners();

    try {
      final result = await _service.searchVideos(
        tag: clean,
        page: 1,
        limit: 20,
      );
      if (_tag != clean) return;
      _videos = result.videos;
      _page = result.page;
      _totalPages = result.totalPages;
      _hasMore = result.hasNext;
    } catch (e) {
      if (_tag != clean) return;
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      if (_tag == clean) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> loadMore() async {
    if (_isLoading || !_hasMore || _tag == null) return;
    final clean = _tag!;
    _isLoading = true;
    notifyListeners();

    try {
      final next = await _service.searchVideos(
        tag: clean,
        page: _page + 1,
        limit: 20,
      );
      if (_tag != clean) return;
      final existing = _videos.map((v) => v['id']?.toString()).toSet();
      final added = <Map<String, dynamic>>[];
      for (final v in next.videos) {
        final id = v['id']?.toString();
        if (id != null && existing.contains(id)) continue;
        added.add(v);
      }
      _videos = [..._videos, ...added];
      _page = next.page;
      _totalPages = next.totalPages;
      _hasMore = next.hasNext;
    } catch (e) {
      if (_tag != clean) return;
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      if (_tag == clean) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> refresh() async {
    final current = _tag;
    if (current == null || current.isEmpty) return;
    await loadFirst(current, force: true);
  }
}