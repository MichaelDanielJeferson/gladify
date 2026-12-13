// import 'package:flutter/foundation.dart';
// import 'package:video_pool/video_pool.dart';
// import '../services/follow/follow_service.dart';
// import '../services/video/get_video_service.dart';
// import '../services/user/user_service.dart';
// import '../services/user/profile_session.dart';
// import '../services/video/like_service.dart';
// import '../services/video/visitor_videos_session.dart';
// import '../services/video/my_videos_session.dart';

// class VideoFeedProvider extends ChangeNotifier {
//   final GetVideoService _service = GetVideoService();
//   final UserService _userService = UserService();
//   final FollowService _followService = FollowService();
//   final List<VideoModel> videos = [];
//   final Map<String, bool> likeOverrides = {};
//   final Map<String, int> likeCountOverrides = {};
//   final LikeService _likeService = LikeService();
//   final Set<String> _pendingLike = {};
//   bool isLikePending(String videoId) => _pendingLike.contains(videoId);
//   final Map<String, bool> followOverrides = {};
//   final Set<String> _pendingFollow = {};
//   String selectedFeedType = 'FOR_YOU';
//   int currentPage = 1;
//   int totalPages = 1;
//   int currentIndex = 0;
//   bool isLoadingFeed = false;
//   bool isLoadingMore = false;
//   String? feedError;
//   int _requestId = 0;
//   String? _currentUserId;
//   String? get currentUserId => _currentUserId;
//   int _feedVersion = 0;
//   int get feedVersion => _feedVersion;
//   List<VideoSource>? _sourcesCache;
//   int _cachedVersion = -1;
//   int _cachedLength = -1;
//   final Map<String, int> commentCountOverrides = {};
//   final Map<String, int> followerCountOverrides = {};

//   List<VideoSource> get videoSources {
//     if (_sourcesCache != null &&
//         _cachedVersion == _feedVersion &&
//         _cachedLength == videos.length) {
//       return _sourcesCache!;
//     }
//     final sameGeneration = _cachedVersion == _feedVersion && _sourcesCache != null;
//     final start = sameGeneration ? _cachedLength : 0;
//     final result = sameGeneration
//         ? List<VideoSource>.from(_sourcesCache!)
//         : <VideoSource>[];
//     for (int i = start; i < videos.length; i++) {
//       final v = videos[i];
//       result.add(VideoSource(
//         url: v.videoUrl,
//         type: VideoSourceType.network,
//         thumbnailUrl: v.thumbnailUrl,
//       ));
//     }
//     _sourcesCache = result;
//     _cachedVersion = _feedVersion;
//     _cachedLength = videos.length;
//     return result;
//   }

//   List<String> get videoIdsCache => videos.map((v) => v.id).toList();

//   Future<void> loadCurrentUserId() async {
//     try {
//       final id = await _userService.getUserId();
//       if (_currentUserId == id) return;
//       _currentUserId = id;
//       debugPrint('VideoFeedProvider: currentUserId = $_currentUserId');
//       notifyListeners();
//     } catch (e) {
//       debugPrint('VideoFeedProvider: gagal load userId — $e');
//       _currentUserId = null;
//       notifyListeners();
//     }
//   }

//   bool isOwnVideo(VideoModel v) {
//     final uid = _currentUserId?.trim();
//     final ownerId = v.owner.id.trim();
//     if (uid == null || uid.isEmpty) return false;
//     if (ownerId.isEmpty) return false;
//     return ownerId == uid;
//   }
//   bool get hasVideos => videos.isNotEmpty;
//   bool get hasMore => currentPage < totalPages;
//   bool isLiked(VideoModel v) => likeOverrides[v.id] ?? v.isLiked;
//   int likeCount(VideoModel v) => likeCountOverrides[v.id] ?? v.likeCount;
//   bool isFollowed(VideoModel v) => followOverrides[v.owner.id] ?? v.owner.isFollowed;
//   bool isFollowPending(String ownerId) => _pendingFollow.contains(ownerId);
//   bool isFollowedById(String ownerId, {bool fallback = false}) => followOverrides[ownerId] ?? fallback;
//   Future<bool> followUser(String ownerId) => _setFollow(ownerId, true);
//   Future<bool> unfollowUser(String ownerId) => _setFollow(ownerId, false);
//   int commentCount(VideoModel v) => commentCountOverrides[v.id] ?? v.commentCount;

//   void incrementCommentCount(String videoId, [int delta = 1]) {
//     final id = videoId.trim();
//     if (id.isEmpty) return;
//     final idx = videos.indexWhere((v) => v.id == id);
//     final base = commentCountOverrides[id] ?? (idx != -1 ? videos[idx].commentCount : 0);
//     final next = base + delta;
//     commentCountOverrides[id] = next < 0 ? 0 : next;
//     notifyListeners();
//   }

//   int followerCountOf(String ownerId, {int fallback = 0}) {
//     final id = ownerId.trim();
//     if (id.isEmpty) return fallback;
//     final override = followerCountOverrides[id];
//     if (override != null) return override;
//     for (final v in videos) {
//       if (v.owner.id == id) return v.owner.followerCount;
//     }
//     return fallback;
//   }

//   bool _findOwnerFollowed(String ownerId) {
//     for (final v in videos) {
//       if (v.owner.id == ownerId) return v.owner.isFollowed;
//     }
//     return false;
//   }

//   int _findOwnerFollower(String ownerId) {
//     for (final v in videos) {
//       if (v.owner.id == ownerId) return v.owner.followerCount;
//     }
//     return 0;
//   }

//   Future<bool> _setFollow(String ownerId, bool target) async {
//     final id = ownerId.trim();
//     if (id.isEmpty || id == _currentUserId) return true;
//     if (_pendingFollow.contains(id)) return true;
//     final wasFollowed = followOverrides[id] ?? _findOwnerFollowed(id);
//     final baseFollower = followerCountOverrides[id] ?? _findOwnerFollower(id);
//     _pendingFollow.add(id);
//     followOverrides[id] = target;
//     followerCountOverrides[id] = target
//         ? baseFollower + 1
//         : (baseFollower > 0 ? baseFollower - 1 : 0);
//     notifyListeners();
//     bool success = false;
//     try {
//       final request = target ? _followService.follow(id) : _followService.unfollow(id);
//       await request.timeout(const Duration(seconds: 25));
//       success = true;
//     } catch (e) {
//       debugPrint('FOLLOW ERROR (target: $target): $e');
//       followOverrides[id] = wasFollowed;
//       followerCountOverrides[id] = baseFollower;
//     } finally {
//       _pendingFollow.remove(id);
//       notifyListeners();
//     }
//     if (success) {
//       ProfileSession.instance.adjustFollowingCount(target ? 1 : -1);
//     }
//     return success;
//   }

//   Future<void> loadInitial({
//     String? type,
//     bool? requireAuth,
//   }) async {
//     await loadCurrentUserId();
//     final feedType = type ?? selectedFeedType;
//     final requestId = ++_requestId;
//     isLoadingFeed = true;
//     feedError = null;
//     currentPage = 1;
//     totalPages = 1;
//     currentIndex = 0;
//     videos.clear();
//     likeOverrides.clear();
//     likeCountOverrides.clear();
//     commentCountOverrides.clear();
//     followerCountOverrides.clear();
//     followOverrides.removeWhere((k, _) => !_pendingFollow.contains(k));
//     notifyListeners();
//     try {
//       final result = await _service.getFeed(
//         page: 1,
//         limit: 20,
//         type: feedType,
//         requireAuth: requireAuth ?? (feedType == 'FOLLOWING'),
//       );
//       if (requestId != _requestId) return;
//       videos.addAll(result.videos);
//       currentPage = result.meta.page;
//       totalPages = result.meta.totalPages;
//       selectedFeedType = feedType;
//       isLoadingFeed = false;
//       feedError = null;
//     } catch (e) {
//       if (requestId != _requestId) return;
//       isLoadingFeed = false;
//       feedError = _getErrorMessage(e);
//     }
//     notifyListeners();
//   }

//   Future<void> loadMore() async {
//     if (isLoadingMore || !hasMore || isLoadingFeed) return;
//     final requestId = _requestId;
//     final feedType = selectedFeedType;
//     final nextPage = currentPage + 1;
//     isLoadingMore = true;
//     notifyListeners();
//     try {
//       final result = await _service.getFeed(
//         page: nextPage,
//         limit: 20,
//         type: feedType,
//         requireAuth: feedType == 'FOLLOWING',
//       );
//       if (requestId != _requestId || feedType != selectedFeedType) return;
//       videos.addAll(result.videos);
//       currentPage = result.meta.page;
//       totalPages = result.meta.totalPages;
//     } catch (e) {
//       debugPrint('LOAD MORE ERROR: $e');
//     } finally {
//       if (requestId == _requestId) {
//         isLoadingMore = false;
//         notifyListeners();
//       }
//     }
//   }

//   void setCurrentIndex(int index) {
//     if (currentIndex == index) return;
//     currentIndex = index;
//     notifyListeners();
//     if (index >= videos.length - 3) {
//       loadMore();
//     }
//   }

//   Future<String?> toggleLike(VideoModel v) async {
//     final id = v.id;
//     if (_pendingLike.contains(id)) return null;
//     final oldLiked = isLiked(v);
//     final oldCount = likeCount(v);
//     final newLiked = !oldLiked;
//     final newCount = newLiked ? oldCount + 1 : (oldCount > 0 ? oldCount - 1 : 0);
//     final requestId = _requestId;
//     _pendingLike.add(id);
//     likeOverrides[id] = newLiked;
//     likeCountOverrides[id] = newCount;
//     notifyListeners();
//     String? error;
//     try {
//       final request = newLiked ? _likeService.like(id) : _likeService.unlike(id);
//       await request.timeout(const Duration(seconds: 25));
//     } catch (e) {
//       debugPrint('LIKE ERROR (target: $newLiked, id: $id): $e');
//       error = e.toString().replaceFirst('Exception: ', '');
//       if (requestId == _requestId) {
//         likeOverrides[id] = oldLiked;
//         likeCountOverrides[id] = oldCount;
//       }
//     } finally {
//       _pendingLike.remove(id);
//       notifyListeners();
//     }

//     if (error == null) {
//       VisitorVideosSession.instance.applyLike(
//         ownerId: v.owner.id,
//         videoId: id,
//         isLiked: newLiked,
//         likeCount: newCount,
//       );

//       MyVideosSession.instance.applyLike(
//         videoId: id,
//         isLiked: newLiked,
//         likeCount: newCount,
//         videoData: newLiked ? _videoToMap(v) : null,
//       );
//     }
//     return error;
//   }

//   Map<String, dynamic> _videoToMap(VideoModel v) {
//     return <String, dynamic>{
//       'id': v.id,
//       'videoUrl': v.videoUrl,
//       'thumbnailUrl': v.thumbnailUrl,
//       'description': v.description,
//       'tags': v.tags,
//       'videoType': v.videoType,
//       'likeCount': v.likeCount,
//       'commentCount': v.commentCount,
//       'shareCount': v.shareCount,
//       'viewCount': v.viewCount,
//       'isLiked': v.isLiked,
//       'createdAt': v.createdAt?.toIso8601String(),
//       'width': v.width,
//       'height': v.height,
//       'aspectRatio': v.aspectRatio,
//       'duration': v.duration,
//       'owner': {
//         'id': v.owner.id,
//         'username': v.owner.username,
//         'photoUrl': v.owner.photoUrl,
//         'followerCount': v.owner.followerCount,
//         'followingCount': v.owner.followingCount,
//         'bio': v.owner.bio,
//         'links': v.owner.links,
//         'isFollowed': v.owner.isFollowed,
//       },
//     };
//   }

//   String _getErrorMessage(Object error) {
//     if (error is FeedLoginRequiredException) {
//       return 'Silakan login untuk melihat video yang Anda ikuti.';
//     }
//     if (error is VideoFeedUnauthorizedException) {
//       return 'Akses feed tidak diizinkan.';
//     }
//     return error.toString().replaceFirst('Exception: ', '');
//   }

//   Future<void> refreshFeed({String? type}) async {
//     final feedType = type ?? selectedFeedType;
//     final requestId = ++_requestId;
//     debugPrint('REFRESH VIDEO FEED — type: $feedType');
//     isLoadingFeed = true;
//     isLoadingMore = false;
//     feedError = null;
//     notifyListeners();
//     try {
//       await loadCurrentUserId();
//       if (requestId != _requestId) return;
//       final result = await _service.getFeed(
//         page: 1,
//         limit: 20,
//         type: feedType,
//         requireAuth: feedType == 'FOLLOWING',
//       );
//       if (requestId != _requestId) return;
//       videos
//         ..clear()
//         ..addAll(result.videos);
//       _feedVersion++;
//       currentPage = result.meta.page;
//       totalPages = result.meta.totalPages;
//       currentIndex = 0;
//       selectedFeedType = feedType;
//       likeOverrides.clear();
//       likeCountOverrides.clear();
//       commentCountOverrides.clear();
//       followerCountOverrides.clear();
//       followOverrides.removeWhere((k, _) => !_pendingFollow.contains(k));
//       debugPrint('REFRESH BERHASIL — ${videos.length} video');
//     } catch (e) {
//       if (requestId != _requestId) return;
//       feedError = _getErrorMessage(e);
//       debugPrint('REFRESH VIDEO FEED ERROR: $e');
//     } finally {
//       if (requestId == _requestId) {
//         isLoadingFeed = false;
//         notifyListeners();
//       }
//     }
//   }
// }










import 'package:flutter/foundation.dart';
import 'package:video_pool/video_pool.dart';
import '../services/follow/follow_service.dart';
import '../services/video/get_video_service.dart';
import '../services/user/user_service.dart';
import '../services/user/profile_session.dart';
import '../services/video/like_service.dart';
import '../services/video/share_service.dart';
import '../services/video/visitor_videos_session.dart';
import '../services/video/my_videos_session.dart';

class VideoFeedProvider extends ChangeNotifier {
  final GetVideoService _service = GetVideoService();
  final UserService _userService = UserService();
  final FollowService _followService = FollowService();
  final List<VideoModel> videos = [];
  final Map<String, bool> likeOverrides = {};
  final Map<String, int> likeCountOverrides = {};
  final LikeService _likeService = LikeService();
  final ShareService _shareService = ShareService();
  final Set<String> _pendingLike = {};
  bool isLikePending(String videoId) => _pendingLike.contains(videoId);
  final Map<String, bool> followOverrides = {};
  final Set<String> _pendingFollow = {};
  String selectedFeedType = 'FOR_YOU';
  int currentPage = 1;
  int totalPages = 1;
  int currentIndex = 0;
  bool isLoadingFeed = false;
  bool isLoadingMore = false;
  String? feedError;
  int _requestId = 0;
  String? _currentUserId;
  String? get currentUserId => _currentUserId;
  int _feedVersion = 0;
  int get feedVersion => _feedVersion;
  List<VideoSource>? _sourcesCache;
  int _cachedVersion = -1;
  int _cachedLength = -1;
  final Map<String, int> commentCountOverrides = {};
  final Map<String, int> followerCountOverrides = {};
  final Map<String, int> shareCountOverrides = {};
  final Set<String> _pendingShare = {};
  final Map<String, String> _shareLinkCache = {};

  List<VideoSource> get videoSources {
    if (_sourcesCache != null &&
        _cachedVersion == _feedVersion &&
        _cachedLength == videos.length) {
      return _sourcesCache!;
    }
    final sameGeneration =
        _cachedVersion == _feedVersion && _sourcesCache != null;
    final start = sameGeneration ? _cachedLength : 0;
    final result = sameGeneration
        ? List<VideoSource>.from(_sourcesCache!)
        : <VideoSource>[];
    for (int i = start; i < videos.length; i++) {
      final v = videos[i];
      result.add(VideoSource(
        url: v.videoUrl,
        type: VideoSourceType.network,
        thumbnailUrl: v.thumbnailUrl,
      ));
    }
    _sourcesCache = result;
    _cachedVersion = _feedVersion;
    _cachedLength = videos.length;
    return result;
  }

  List<String> get videoIdsCache => videos.map((v) => v.id).toList();

  Future<void> loadCurrentUserId() async {
    try {
      final id = await _userService.getUserId();
      if (_currentUserId == id) return;
      _currentUserId = id;
      debugPrint('VideoFeedProvider: currentUserId = $_currentUserId');
      notifyListeners();
    } catch (e) {
      debugPrint('VideoFeedProvider: gagal load userId — $e');
      _currentUserId = null;
      notifyListeners();
    }
  }

  bool isOwnVideo(VideoModel v) {
    final uid = _currentUserId?.trim();
    final ownerId = v.owner.id.trim();
    if (uid == null || uid.isEmpty) return false;
    if (ownerId.isEmpty) return false;
    return ownerId == uid;
  }

  bool get hasVideos => videos.isNotEmpty;
  bool get hasMore => currentPage < totalPages;
  bool isLiked(VideoModel v) => likeOverrides[v.id] ?? v.isLiked;
  int likeCount(VideoModel v) => likeCountOverrides[v.id] ?? v.likeCount;
  bool isFollowed(VideoModel v) =>
      followOverrides[v.owner.id] ?? v.owner.isFollowed;
  bool isFollowPending(String ownerId) => _pendingFollow.contains(ownerId);
  bool isFollowedById(String ownerId, {bool fallback = false}) =>
      followOverrides[ownerId] ?? fallback;
  Future<bool> followUser(String ownerId) => _setFollow(ownerId, true);
  Future<bool> unfollowUser(String ownerId) => _setFollow(ownerId, false);
  int commentCount(VideoModel v) =>
      commentCountOverrides[v.id] ?? v.commentCount;

  // ============================================================
  // FOLLOWER / VERIFIED — REACTIVE HELPERS
  // ============================================================

  /// Follower count efektif untuk seorang owner.
  /// Prioritas:
  ///   1. override optimistic (follow/unfollow belum/telah sukses)
  ///   2. data video di feed (kalau owner punya video di feed)
  ///   3. [fallback] (biasanya dari data awal / visitor data)
  int followerCountOf(String ownerId, {int fallback = 0}) {
    final id = ownerId.trim();
    if (id.isEmpty) return fallback;
    final override = followerCountOverrides[id];
    if (override != null) return override;
    for (final v in videos) {
      if (v.owner.id == id) return v.owner.followerCount;
    }
    return fallback;
  }

  /// Versi reaktif dari `owner.isVerified`.
  /// Verified = follower count efektif > 0.
  bool isOwnerVerified(String ownerId, {int fallback = 0}) {
    return followerCountOf(ownerId, fallback: fallback) > 0;
  }

  // ============================================================
  // SHARE COUNT
  // ============================================================

  int shareCount(VideoModel v) => shareCountOverrides[v.id] ?? v.shareCount;

  bool isSharePending(String videoId) => _pendingShare.contains(videoId);

  String? shareLinkOf(String videoId) => _shareLinkCache[videoId];

  Future<String?> toggleShare(VideoModel v) async {
    final id = v.id.trim();
    if (id.isEmpty) return null;
    if (_pendingShare.contains(id)) return null;

    final requestId = _requestId;
    _pendingShare.add(id);
    notifyListeners();

    String? shareLink;
    String? error;
    try {
      shareLink = await _shareService.shareVideo(id);
    } catch (e) {
      debugPrint('SHARE ERROR (id: $id): $e');
      error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _pendingShare.remove(id);
    }

    if (error != null || shareLink == null) {
      if (requestId == _requestId) notifyListeners();
      return null;
    }

    int? newCount;
    if (requestId == _requestId) {
      final oldCount = shareCount(v);
      newCount = oldCount + 1;
      shareCountOverrides[id] = newCount;
      _shareLinkCache[id] = shareLink;
      notifyListeners();
    } else {
      newCount = shareCountOverrides[id] ?? (v.shareCount + 1);
    }

    VisitorVideosSession.instance.applyShare(
      ownerId: v.owner.id,
      videoId: id,
      shareCount: newCount,
    );

    MyVideosSession.instance.applyShare(
      videoId: id,
      shareCount: newCount,
    );

    return shareLink;
  }

  void applyShareToFeed(String videoId, int newShareCount) {
    final id = videoId.trim();
    if (id.isEmpty) return;
    shareCountOverrides[id] = newShareCount < 0 ? 0 : newShareCount;
    notifyListeners();
  }

  void incrementCommentCount(String videoId, [int delta = 1]) {
    final id = videoId.trim();
    if (id.isEmpty) return;
    final idx = videos.indexWhere((v) => v.id == id);
    final base = commentCountOverrides[id] ??
        (idx != -1 ? videos[idx].commentCount : 0);
    final next = base + delta;
    commentCountOverrides[id] = next < 0 ? 0 : next;
    notifyListeners();
  }

  bool _findOwnerFollowed(String ownerId) {
    for (final v in videos) {
      if (v.owner.id == ownerId) return v.owner.isFollowed;
    }
    return false;
  }

  int _findOwnerFollower(String ownerId) {
    for (final v in videos) {
      if (v.owner.id == ownerId) return v.owner.followerCount;
    }
    return 0;
  }

  Future<bool> _setFollow(String ownerId, bool target) async {
    final id = ownerId.trim();
    if (id.isEmpty || id == _currentUserId) return true;
    if (_pendingFollow.contains(id)) return true;
    final wasFollowed = followOverrides[id] ?? _findOwnerFollowed(id);
    final baseFollower = followerCountOverrides[id] ?? _findOwnerFollower(id);

    // -------- OPTIMISTIC UPDATE --------
    _pendingFollow.add(id);
    followOverrides[id] = target;
    followerCountOverrides[id] = target
        ? baseFollower + 1
        : (baseFollower > 0 ? baseFollower - 1 : 0);
    notifyListeners();

    bool success = false;
    try {
      final request =
          target ? _followService.follow(id) : _followService.unfollow(id);
      await request.timeout(const Duration(seconds: 25));
      success = true;
    } catch (e) {
      debugPrint('FOLLOW ERROR (target: $target): $e');
      // -------- ROLLBACK (request gagal -> data lokal tidak disimpan) --------
      followOverrides[id] = wasFollowed;
      followerCountOverrides[id] = baseFollower;
    } finally {
      _pendingFollow.remove(id);
      notifyListeners();
    }
    if (success) {
      // hanya update following count profile saat request benar-benar sukses
      ProfileSession.instance.adjustFollowingCount(target ? 1 : -1);
    }
    return success;
  }

  Future<void> loadInitial({
    String? type,
    bool? requireAuth,
  }) async {
    await loadCurrentUserId();
    final feedType = type ?? selectedFeedType;
    final requestId = ++_requestId;
    isLoadingFeed = true;
    feedError = null;
    currentPage = 1;
    totalPages = 1;
    currentIndex = 0;
    videos.clear();
    likeOverrides.clear();
    likeCountOverrides.clear();
    commentCountOverrides.clear();
    followerCountOverrides.clear();
    shareCountOverrides.clear();
    _shareLinkCache.clear();
    followOverrides.removeWhere((k, _) => !_pendingFollow.contains(k));
    notifyListeners();
    try {
      final result = await _service.getFeed(
        page: 1,
        limit: 20,
        type: feedType,
        requireAuth: requireAuth ?? (feedType == 'FOLLOWING'),
      );
      if (requestId != _requestId) return;
      videos.addAll(result.videos);
      currentPage = result.meta.page;
      totalPages = result.meta.totalPages;
      selectedFeedType = feedType;
      isLoadingFeed = false;
      feedError = null;
    } catch (e) {
      if (requestId != _requestId) return;
      isLoadingFeed = false;
      feedError = _getErrorMessage(e);
    }
    notifyListeners();
  }

  Future<void> loadMore() async {
    if (isLoadingMore || !hasMore || isLoadingFeed) return;
    final requestId = _requestId;
    final feedType = selectedFeedType;
    final nextPage = currentPage + 1;
    isLoadingMore = true;
    notifyListeners();
    try {
      final result = await _service.getFeed(
        page: nextPage,
        limit: 20,
        type: feedType,
        requireAuth: feedType == 'FOLLOWING',
      );
      if (requestId != _requestId || feedType != selectedFeedType) return;
      videos.addAll(result.videos);
      currentPage = result.meta.page;
      totalPages = result.meta.totalPages;
    } catch (e) {
      debugPrint('LOAD MORE ERROR: $e');
    } finally {
      if (requestId == _requestId) {
        isLoadingMore = false;
        notifyListeners();
      }
    }
  }

  void setCurrentIndex(int index) {
    if (currentIndex == index) return;
    currentIndex = index;
    notifyListeners();
    if (index >= videos.length - 3) {
      loadMore();
    }
  }

  Future<String?> toggleLike(VideoModel v) async {
    final id = v.id;
    if (_pendingLike.contains(id)) return null;
    final oldLiked = isLiked(v);
    final oldCount = likeCount(v);
    final newLiked = !oldLiked;
    final newCount =
        newLiked ? oldCount + 1 : (oldCount > 0 ? oldCount - 1 : 0);
    final requestId = _requestId;
    _pendingLike.add(id);
    likeOverrides[id] = newLiked;
    likeCountOverrides[id] = newCount;
    notifyListeners();
    String? error;
    try {
      final request =
          newLiked ? _likeService.like(id) : _likeService.unlike(id);
      await request.timeout(const Duration(seconds: 25));
    } catch (e) {
      debugPrint('LIKE ERROR (target: $newLiked, id: $id): $e');
      error = e.toString().replaceFirst('Exception: ', '');
      if (requestId == _requestId) {
        likeOverrides[id] = oldLiked;
        likeCountOverrides[id] = oldCount;
      }
    } finally {
      _pendingLike.remove(id);
      notifyListeners();
    }

    if (error == null) {
      VisitorVideosSession.instance.applyLike(
        ownerId: v.owner.id,
        videoId: id,
        isLiked: newLiked,
        likeCount: newCount,
      );

      MyVideosSession.instance.applyLike(
        videoId: id,
        isLiked: newLiked,
        likeCount: newCount,
        videoData: newLiked ? _videoToMap(v) : null,
      );
    }
    return error;
  }

  Map<String, dynamic> _videoToMap(VideoModel v) {
    return <String, dynamic>{
      'id': v.id,
      'videoUrl': v.videoUrl,
      'thumbnailUrl': v.thumbnailUrl,
      'description': v.description,
      'tags': v.tags,
      'videoType': v.videoType,
      'likeCount': v.likeCount,
      'commentCount': v.commentCount,
      'shareCount': v.shareCount,
      'viewCount': v.viewCount,
      'isLiked': v.isLiked,
      'createdAt': v.createdAt?.toIso8601String(),
      'width': v.width,
      'height': v.height,
      'aspectRatio': v.aspectRatio,
      'duration': v.duration,
      'owner': {
        'id': v.owner.id,
        'username': v.owner.username,
        'photoUrl': v.owner.photoUrl,
        'followerCount': v.owner.followerCount,
        'followingCount': v.owner.followingCount,
        'bio': v.owner.bio,
        'links': v.owner.links,
        'isFollowed': v.owner.isFollowed,
      },
    };
  }

  String _getErrorMessage(Object error) {
    if (error is FeedLoginRequiredException) {
      return 'Silakan login untuk melihat video yang Anda ikuti.';
    }
    if (error is VideoFeedUnauthorizedException) {
      return 'Akses feed tidak diizinkan.';
    }
    return error.toString().replaceFirst('Exception: ', '');
  }

  Future<void> refreshFeed({String? type}) async {
    final feedType = type ?? selectedFeedType;
    final requestId = ++_requestId;
    debugPrint('REFRESH VIDEO FEED — type: $feedType');
    isLoadingFeed = true;
    isLoadingMore = false;
    feedError = null;
    notifyListeners();
    try {
      await loadCurrentUserId();
      if (requestId != _requestId) return;
      final result = await _service.getFeed(
        page: 1,
        limit: 20,
        type: feedType,
        requireAuth: feedType == 'FOLLOWING',
      );
      if (requestId != _requestId) return;
      videos
        ..clear()
        ..addAll(result.videos);
      _feedVersion++;
      currentPage = result.meta.page;
      totalPages = result.meta.totalPages;
      currentIndex = 0;
      selectedFeedType = feedType;
      likeOverrides.clear();
      likeCountOverrides.clear();
      commentCountOverrides.clear();
      followerCountOverrides.clear();
      shareCountOverrides.clear();
      _shareLinkCache.clear();
      followOverrides.removeWhere((k, _) => !_pendingFollow.contains(k));
      debugPrint('REFRESH BERHASIL — ${videos.length} video');
    } catch (e) {
      if (requestId != _requestId) return;
      feedError = _getErrorMessage(e);
      debugPrint('REFRESH VIDEO FEED ERROR: $e');
    } finally {
      if (requestId == _requestId) {
        isLoadingFeed = false;
        notifyListeners();
      }
    }
  }
}