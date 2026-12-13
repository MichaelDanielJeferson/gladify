// import 'package:flutter/foundation.dart';
// import 'video_by_userid_service.dart';

// class MyVideosSession extends ChangeNotifier {
//   MyVideosSession._();
//   static final MyVideosSession instance = MyVideosSession._();

//   // ===== Video milik sendiri =====
//   String? _userId;
//   List<Map<String, dynamic>> _videos = [];
//   List<Map<String, dynamic>> _gridVideos = [];
//   VideoPageMeta? _meta;
//   bool _isLoading = false;
//   bool _isLoaded = false;
//   String? _error;

//   String? get userId => _userId;
//   bool get isLoading => _isLoading;
//   bool get isLoaded => _isLoaded;
//   String? get error => _error;
//   VideoPageMeta? get meta => _meta;
//   List<Map<String, dynamic>> get videos => List.of(_videos);
//   List<Map<String, dynamic>> get gridVideos => List.of(_gridVideos);
//   bool belongsToUser(String userId) => _userId != null && _userId == userId.trim();

//   // ===== Video yang disukai =====
//   String? _likedUserId;
//   List<Map<String, dynamic>> _likedVideos = [];
//   List<Map<String, dynamic>> _likedGridVideos = [];
//   VideoPageMeta? _likedMeta;
//   bool _isLikedLoading = false;
//   bool _isLikedLoaded = false;
//   String? _likedError;

//   String? get likedUserId => _likedUserId;
//   bool get isLikedLoading => _isLikedLoading;
//   bool get isLikedLoaded => _isLikedLoaded;
//   String? get likedError => _likedError;
//   VideoPageMeta? get likedMeta => _likedMeta;
//   List<Map<String, dynamic>> get likedVideos => List.of(_likedVideos);
//   List<Map<String, dynamic>> get likedGridVideos => List.of(_likedGridVideos);
//   bool likedBelongsToUser(String userId) =>
//       _likedUserId != null && _likedUserId == userId.trim();

//   // ===== Video milik sendiri =====
//   void markLoading(String userId) {
//     final clean = userId.trim();
//     if (_userId != clean) _resetData();
//     _userId = clean;
//     _isLoading = true;
//     _error = null;
//     notifyListeners();
//   }

//   void setFirstPage(String userId, VideoByUseridResult result) {
//     _userId = userId.trim();
//     _videos = List.of(result.videos);
//     _gridVideos = _videos.map(_toGridItem).toList();
//     _meta = result.meta;
//     _isLoaded = true;
//     _error = null;
//     notifyListeners();
//   }

//   void appendPage(VideoByUseridResult result) {
//     final existing = _videos.map((v) => v['id']?.toString()).toSet();
//     for (final v in result.videos) {
//       final id = v['id']?.toString();
//       if (id != null && existing.contains(id)) continue;
//       _videos.add(v);
//       _gridVideos.add(_toGridItem(v));
//     }
//     _meta = result.meta;
//     notifyListeners();
//   }

//   void finishLoading() {
//     _isLoading = false;
//     notifyListeners();
//   }

//   void setError(String message) {
//     _isLoading = false;
//     _error = message;
//     notifyListeners();
//   }

//   // ===== Video yang disukai =====
//   void markLikedLoading(String userId) {
//     final clean = userId.trim();
//     if (_likedUserId != clean) _resetLikedData();
//     _likedUserId = clean;
//     _isLikedLoading = true;
//     _likedError = null;
//     notifyListeners();
//   }

//   void setLikedFirstPage(String userId, VideoByUseridResult result) {
//     _likedUserId = userId.trim();
//     _likedVideos = List.of(result.videos);
//     _likedGridVideos = _likedVideos.map(_toGridItem).toList();
//     _likedMeta = result.meta;
//     _isLikedLoaded = true;
//     _likedError = null;
//     notifyListeners();
//   }

//   void appendLikedPage(VideoByUseridResult result) {
//     final existing = _likedVideos.map((v) => v['id']?.toString()).toSet();
//     for (final v in result.videos) {
//       final id = v['id']?.toString();
//       if (id != null && existing.contains(id)) continue;
//       _likedVideos.add(v);
//       _likedGridVideos.add(_toGridItem(v));
//     }
//     _likedMeta = result.meta;
//     notifyListeners();
//   }

//   void finishLikedLoading() {
//     _isLikedLoading = false;
//     notifyListeners();
//   }

//   void setLikedError(String message) {
//     _isLikedLoading = false;
//     _likedError = message;
//     notifyListeners();
//   }

//   // ===== BARU: Apply like secara lokal setelah sukses kirim ke backend =====
//   /// Update status like pada video yang ada di list manapun yang dimiliki
//   /// session ini (my videos + liked videos).
//   ///
//   /// - [videoId] id video yang di-like/unlike
//   /// - [isLiked] status like baru
//   /// - [likeCount] jumlah like baru
//   /// - [videoData] data video (wajib diisi saat [isLiked] == true dan video
//   ///   belum ada di list liked, supaya video baru bisa langsung muncul di
//   ///   halaman "Video yang disukai")
//   void applyLike({
//     required String videoId,
//     required bool isLiked,
//     required int likeCount,
//     Map<String, dynamic>? videoData,
//   }) {
//     final id = videoId.trim();
//     if (id.isEmpty) return;

//     bool changed = false;

//     void patch(List<Map<String, dynamic>> list, {required bool isGrid}) {
//       for (int i = 0; i < list.length; i++) {
//         if (list[i]['id']?.toString() != id) continue;
//         list[i] = <String, dynamic>{
//           ...list[i],
//           'isLiked': isLiked,
//           'likeCount': likeCount,
//           if (isGrid) 'like': likeCount,
//         };
//         changed = true;
//         break;
//       }
//     }

//     // Update my videos (kalau video ini milik sendiri)
//     patch(_videos, isGrid: false);
//     patch(_gridVideos, isGrid: true);

//     // Update liked videos
//     patch(_likedVideos, isGrid: false);
//     patch(_likedGridVideos, isGrid: true);

//     // Tambah ke liked list jika baru di-like dan datanya tersedia
//     if (isLiked && videoData != null) {
//       final exists = _likedVideos.any((v) => v['id']?.toString() == id);
//       if (!exists) {
//         final merged = <String, dynamic>{
//           ...videoData,
//           'isLiked': true,
//           'likeCount': likeCount,
//         };
//         _likedVideos.insert(0, merged);
//         _likedGridVideos.insert(0, _toGridItem(merged));
//         changed = true;
//       }
//     }

//     // Hapus dari liked list jika di-unlike
//     if (!isLiked) {
//       final before = _likedVideos.length;
//       _likedVideos.removeWhere((v) => v['id']?.toString() == id);
//       _likedGridVideos.removeWhere((v) => v['id']?.toString() == id);
//       if (_likedVideos.length != before) changed = true;
//     }

//     if (changed) notifyListeners();
//   }

//   // ===== Umum =====
//   void clear() {
//     _resetData();
//     _resetLikedData();
//     _userId = null;
//     _likedUserId = null;
//     _isLoading = false;
//     _isLikedLoading = false;
//     _error = null;
//     _likedError = null;
//     notifyListeners();
//   }

//   void _resetData() {
//     _videos = [];
//     _gridVideos = [];
//     _meta = null;
//     _isLoaded = false;
//   }

//   void _resetLikedData() {
//     _likedVideos = [];
//     _likedGridVideos = [];
//     _likedMeta = null;
//     _isLikedLoaded = false;
//   }

//   static Map<String, dynamic> _toGridItem(Map<String, dynamic> v) {
//     final owner = v['owner'];
//     final ownerId = owner is Map ? owner['id']?.toString() : null;

//     return <String, dynamic>{
//       ...v,
//       'video': v['videoUrl'],
//       'thumbnail': v['thumbnailUrl'],
//       'thumbnailUrl': v['thumbnailUrl'],
//       'viewer': v['viewCount'] ?? 0,
//       'like': v['likeCount'] ?? 0,
//       'comment': v['commentCount'] ?? 0,
//       'share': v['shareCount'] ?? 0,
//       'chat': v['chatCount'] ?? 0,
//       if (ownerId != null && ownerId.isNotEmpty) 'ownerId': ownerId,
//     };
//   }
// }










import 'package:flutter/foundation.dart';
import 'video_by_userid_service.dart';

class MyVideosSession extends ChangeNotifier {
  MyVideosSession._();
  static final MyVideosSession instance = MyVideosSession._();

  // ===== Video milik sendiri =====
  String? _userId;
  List<Map<String, dynamic>> _videos = [];
  List<Map<String, dynamic>> _gridVideos = [];
  VideoPageMeta? _meta;
  bool _isLoading = false;
  bool _isLoaded = false;
  String? _error;

  String? get userId => _userId;
  bool get isLoading => _isLoading;
  bool get isLoaded => _isLoaded;
  String? get error => _error;
  VideoPageMeta? get meta => _meta;
  List<Map<String, dynamic>> get videos => List.of(_videos);
  List<Map<String, dynamic>> get gridVideos => List.of(_gridVideos);
  bool belongsToUser(String userId) =>
      _userId != null && _userId == userId.trim();

  // ===== Video yang disukai =====
  String? _likedUserId;
  List<Map<String, dynamic>> _likedVideos = [];
  List<Map<String, dynamic>> _likedGridVideos = [];
  VideoPageMeta? _likedMeta;
  bool _isLikedLoading = false;
  bool _isLikedLoaded = false;
  String? _likedError;

  String? get likedUserId => _likedUserId;
  bool get isLikedLoading => _isLikedLoading;
  bool get isLikedLoaded => _isLikedLoaded;
  String? get likedError => _likedError;
  VideoPageMeta? get likedMeta => _likedMeta;
  List<Map<String, dynamic>> get likedVideos => List.of(_likedVideos);
  List<Map<String, dynamic>> get likedGridVideos => List.of(_likedGridVideos);
  bool likedBelongsToUser(String userId) =>
      _likedUserId != null && _likedUserId == userId.trim();

  // ===== Video milik sendiri =====
  void markLoading(String userId) {
    final clean = userId.trim();
    if (_userId != clean) _resetData();
    _userId = clean;
    _isLoading = true;
    _error = null;
    notifyListeners();
  }

  void setFirstPage(String userId, VideoByUseridResult result) {
    _userId = userId.trim();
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

  void finishLoading() {
    _isLoading = false;
    notifyListeners();
  }

  void setError(String message) {
    _isLoading = false;
    _error = message;
    notifyListeners();
  }

  // ===== Video yang disukai =====
  void markLikedLoading(String userId) {
    final clean = userId.trim();
    if (_likedUserId != clean) _resetLikedData();
    _likedUserId = clean;
    _isLikedLoading = true;
    _likedError = null;
    notifyListeners();
  }

  void setLikedFirstPage(String userId, VideoByUseridResult result) {
    _likedUserId = userId.trim();
    _likedVideos = List.of(result.videos);
    _likedGridVideos = _likedVideos.map(_toGridItem).toList();
    _likedMeta = result.meta;
    _isLikedLoaded = true;
    _likedError = null;
    notifyListeners();
  }

  void appendLikedPage(VideoByUseridResult result) {
    final existing = _likedVideos.map((v) => v['id']?.toString()).toSet();
    for (final v in result.videos) {
      final id = v['id']?.toString();
      if (id != null && existing.contains(id)) continue;
      _likedVideos.add(v);
      _likedGridVideos.add(_toGridItem(v));
    }
    _likedMeta = result.meta;
    notifyListeners();
  }

  void finishLikedLoading() {
    _isLikedLoading = false;
    notifyListeners();
  }

  void setLikedError(String message) {
    _isLikedLoading = false;
    _likedError = message;
    notifyListeners();
  }

  // ===== Apply like secara lokal setelah sukses kirim ke backend =====
  void applyLike({
    required String videoId,
    required bool isLiked,
    required int likeCount,
    Map<String, dynamic>? videoData,
  }) {
    final id = videoId.trim();
    if (id.isEmpty) return;

    bool changed = false;

    void patch(List<Map<String, dynamic>> list, {required bool isGrid}) {
      for (int i = 0; i < list.length; i++) {
        if (list[i]['id']?.toString() != id) continue;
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

    // Update my videos (kalau video ini milik sendiri)
    patch(_videos, isGrid: false);
    patch(_gridVideos, isGrid: true);

    // Update liked videos
    patch(_likedVideos, isGrid: false);
    patch(_likedGridVideos, isGrid: true);

    // Tambah ke liked list jika baru di-like dan datanya tersedia
    if (isLiked && videoData != null) {
      final exists = _likedVideos.any((v) => v['id']?.toString() == id);
      if (!exists) {
        final merged = <String, dynamic>{
          ...videoData,
          'isLiked': true,
          'likeCount': likeCount,
        };
        _likedVideos.insert(0, merged);
        _likedGridVideos.insert(0, _toGridItem(merged));
        changed = true;
      }
    }

    // Hapus dari liked list jika di-unlike
    if (!isLiked) {
      final before = _likedVideos.length;
      _likedVideos.removeWhere((v) => v['id']?.toString() == id);
      _likedGridVideos.removeWhere((v) => v['id']?.toString() == id);
      if (_likedVideos.length != before) changed = true;
    }

    if (changed) notifyListeners();
  }

  // ===== BARU: Apply share count secara lokal setelah sukses kirim ke backend =====
  /// Update jumlah share pada video yang ada di list manapun yang dimiliki
  /// session ini (my videos + liked videos).
  ///
  /// - [videoId] id video yang di-share
  /// - [shareCount] jumlah share baru (sudah termasuk +1)
  ///
  /// Catatan: share tidak menambah/menghapus video dari list mana pun —
  /// hanya memperbarui angka share count.
  void applyShare({
    required String videoId,
    required int shareCount,
  }) {
    final id = videoId.trim();
    if (id.isEmpty) return;

    final safeCount = shareCount < 0 ? 0 : shareCount;
    bool changed = false;

    void patch(List<Map<String, dynamic>> list, {required bool isGrid}) {
      for (int i = 0; i < list.length; i++) {
        if (list[i]['id']?.toString() != id) continue;
        list[i] = <String, dynamic>{
          ...list[i],
          'shareCount': safeCount,
          if (isGrid) 'share': safeCount,
        };
        changed = true;
        break;
      }
    }

    // Update my videos (kalau video ini milik sendiri)
    patch(_videos, isGrid: false);
    patch(_gridVideos, isGrid: true);

    // Update liked videos (kalau video ini juga muncul di daftar yang disukai)
    patch(_likedVideos, isGrid: false);
    patch(_likedGridVideos, isGrid: true);

    if (changed) notifyListeners();
  }

  // ===== Umum =====
  void clear() {
    _resetData();
    _resetLikedData();
    _userId = null;
    _likedUserId = null;
    _isLoading = false;
    _isLikedLoading = false;
    _error = null;
    _likedError = null;
    notifyListeners();
  }

  void _resetData() {
    _videos = [];
    _gridVideos = [];
    _meta = null;
    _isLoaded = false;
  }

  void _resetLikedData() {
    _likedVideos = [];
    _likedGridVideos = [];
    _likedMeta = null;
    _isLikedLoaded = false;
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