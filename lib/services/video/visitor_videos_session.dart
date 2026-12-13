import 'package:flutter/foundation.dart';
import 'video_by_userid_service.dart';

class VisitorVideosSession extends ChangeNotifier {
  VisitorVideosSession._();
  static final VisitorVideosSession instance = VisitorVideosSession._();

  String? _ownerId;
  List<Map<String, dynamic>> _videos = [];
  List<Map<String, dynamic>> _gridVideos = [];
  VideoPageMeta? _meta;
  bool _isLoading = false;
  bool _isLoaded = false;
  String? _error;

  String? get ownerId => _ownerId;
  bool get isLoading => _isLoading;
  bool get isLoaded => _isLoaded;
  String? get error => _error;
  VideoPageMeta? get meta => _meta;
  List<Map<String, dynamic>> get videos => List.of(_videos);
  List<Map<String, dynamic>> get gridVideos => List.of(_gridVideos);

  bool belongsToOwner(String ownerId) =>
      _ownerId != null && _ownerId == ownerId.trim();

  void markLoading(String ownerId) {
    final clean = ownerId.trim();
    if (_ownerId != clean) _resetData();
    _ownerId = clean;
    _isLoading = true;
    _error = null;
    notifyListeners();
  }

  void setFirstPage(String ownerId, VideoByUseridResult result) {
    _ownerId = ownerId.trim();
    _videos = List.of(result.videos);
    _gridVideos = _videos.map(_toGridItem).toList();
    _meta = result.meta;
    _isLoaded = true;
    _error = null;
    notifyListeners();
  }

  void appendPage(VideoByUseridResult result) {
    final existing = _videos.map((v) => v['id']?.toString()).toSet();
    for (final v in result.videos) {
      final id = v['id']?.toString();
      if (id != null && existing.contains(id)) continue;
      _videos.add(v);
      _gridVideos.add(_toGridItem(v));
    }
    _meta = result.meta;
    notifyListeners();
  }

  void applyLike({
    required String ownerId,
    required String videoId,
    required bool isLiked,
    required int likeCount,
  }) {
    if (!_isLoaded || !belongsToOwner(ownerId)) return;
    bool changed = false;
    void patch(List<Map<String, dynamic>> list, {required bool isGrid}) {
      for (int i = 0; i < list.length; i++) {
        if (list[i]['id']?.toString() != videoId) continue;
        list[i] = <String, dynamic>{
          ...list[i],
          'isLiked': isLiked,
          'likeCount': likeCount,
          if (isGrid) 'like': likeCount,
        };
        changed = true;
        break;
      }
    }
    patch(_videos, isGrid: false);
    patch(_gridVideos, isGrid: true);
    if (changed) notifyListeners();
  }

  /// Sinkronisasi jumlah share untuk video milik owner yang sedang dibuka.
  /// Hanya berlaku jika session ini sudah dimuat dan ownerId cocok.
  void applyShare({
    required String ownerId,
    required String videoId,
    required int shareCount,
  }) {
    if (!_isLoaded || !belongsToOwner(ownerId)) return;
    bool changed = false;
    void patch(List<Map<String, dynamic>> list, {required bool isGrid}) {
      for (int i = 0; i < list.length; i++) {
        if (list[i]['id']?.toString() != videoId) continue;
        list[i] = <String, dynamic>{
          ...list[i],
          'shareCount': shareCount,
          if (isGrid) 'share': shareCount,
        };
        changed = true;
        break;
      }
    }
    patch(_videos, isGrid: false);
    patch(_gridVideos, isGrid: true);
    if (changed) notifyListeners();
  }

  void finishLoading() {
    _isLoading = false;
    notifyListeners();
  }

  void setError(String message) {
    _isLoading = false;
    _error = message;
    notifyListeners();
  }

  void clear() {
    _resetData();
    _ownerId = null;
    _isLoading = false;
    _error = null;
    notifyListeners();
  }

  void _resetData() {
    _videos = [];
    _gridVideos = [];
    _meta = null;
    _isLoaded = false;
  }

  static Map<String, dynamic> _toGridItem(Map<String, dynamic> v) {
    final owner = v['owner'];
    final ownerId = owner is Map ? owner['id']?.toString() : null;
    return <String, dynamic>{
      ...v,
      'video': v['videoUrl'],
      'thumbnail': v['thumbnailUrl'],
      'thumbnailUrl': v['thumbnailUrl'],
      'viewer': v['viewCount'] ?? 0,
      'like': v['likeCount'] ?? 0,
      'comment': v['commentCount'] ?? 0,
      'share': v['shareCount'] ?? 0,
      'chat': v['chatCount'] ?? 0,
      if (ownerId != null && ownerId.isNotEmpty) 'ownerId': ownerId,
    };
  }
}