// lib/services/follow/follow_session.dart
import 'package:flutter/foundation.dart';
import 'get_follower_following_service.dart';

class FollowCacheEntry {
  final List<Map<String, dynamic>> items;
  final int page;
  final int totalItems;
  final int totalPages;

  const FollowCacheEntry({
    required this.items,
    required this.page,
    required this.totalItems,
    required this.totalPages,
  });

  bool get hasMore => page < totalPages;

  FollowCacheEntry copyWith({
    List<Map<String, dynamic>>? items,
    int? page,
    int? totalItems,
    int? totalPages,
  }) {
    return FollowCacheEntry(
      items: items ?? this.items,
      page: page ?? this.page,
      totalItems: totalItems ?? this.totalItems,
      totalPages: totalPages ?? this.totalPages,
    );
  }
}

class FollowSession extends ChangeNotifier {
  FollowSession._();
  static final FollowSession instance = FollowSession._();

  /// Key = userId, value = cache followers/following
  final Map<String, FollowCacheEntry> _followers = {};
  final Map<String, FollowCacheEntry> _following = {};

  /// Key = userId, error terakhir (opsional)
  final Map<String, String> _errors = {};

  /// Key = userId, loading state
  final Set<String> _loadingFollowers = {};
  final Set<String> _loadingFollowing = {};

  // ---------------- FOLLOWERS ----------------
  FollowCacheEntry? followersOf(String userId) => _followers[userId];
  bool hasFollowers(String userId) => _followers.containsKey(userId);
  bool isLoadingFollowers(String userId) => _loadingFollowers.contains(userId);
  String? followersError(String userId) => _errors['followers_$userId'];

  void _setLoadingFollowers(String userId, bool value) {
    if (value) {
      _loadingFollowers.add(userId);
    } else {
      _loadingFollowers.remove(userId);
    }
    notifyListeners();
  }

  // ---------------- FOLLOWING ----------------
  FollowCacheEntry? followingOf(String userId) => _following[userId];
  bool hasFollowing(String userId) => _following.containsKey(userId);
  bool isLoadingFollowing(String userId) => _loadingFollowing.contains(userId);
  String? followingError(String userId) => _errors['following_$userId'];

  void _setLoadingFollowing(String userId, bool value) {
    if (value) {
      _loadingFollowing.add(userId);
    } else {
      _loadingFollowing.remove(userId);
    }
    notifyListeners();
  }

  // ---------------- LOAD ----------------
  Future<void> loadFollowers(
    GetFollowerFollowingService service,
    String userId, {
    bool force = false,
    bool loadMore = false,
  }) async {
    if (userId.trim().isEmpty) return;
    if (_loadingFollowers.contains(userId)) return;
    if (!force && !loadMore && _followers.containsKey(userId)) return;

    final existing = _followers[userId];
    final nextPage = loadMore ? (existing?.page ?? 0) + 1 : 1;

    // Kalau loadMore tapi tidak ada halaman lagi, skip
    if (loadMore && existing != null && !existing.hasMore) return;

    _errors.remove('followers_$userId');
    _setLoadingFollowers(userId, true);

    try {
      final result = await service.fetchFollowers(
        userId: userId,
        page: nextPage,
        limit: 20,
      );

      final merged = loadMore && existing != null
          ? [...existing.items, ...result.items]
          : result.items;

      _followers[userId] = FollowCacheEntry(
        items: merged,
        page: result.page,
        totalItems: result.totalItems,
        totalPages: result.totalPages,
      );
    } catch (e) {
      _errors['followers_$userId'] = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _setLoadingFollowers(userId, false);
    }
  }

  Future<void> loadFollowing(
    GetFollowerFollowingService service,
    String userId, {
    bool force = false,
    bool loadMore = false,
  }) async {
    if (userId.trim().isEmpty) return;
    if (_loadingFollowing.contains(userId)) return;
    if (!force && !loadMore && _following.containsKey(userId)) return;

    final existing = _following[userId];
    final nextPage = loadMore ? (existing?.page ?? 0) + 1 : 1;

    if (loadMore && existing != null && !existing.hasMore) return;

    _errors.remove('following_$userId');
    _setLoadingFollowing(userId, true);

    try {
      final result = await service.fetchFollowing(
        userId: userId,
        page: nextPage,
        limit: 20,
      );

      final merged = loadMore && existing != null
          ? [...existing.items, ...result.items]
          : result.items;

      _following[userId] = FollowCacheEntry(
        items: merged,
        page: result.page,
        totalItems: result.totalItems,
        totalPages: result.totalPages,
      );
    } catch (e) {
      _errors['following_$userId'] = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _setLoadingFollowing(userId, false);
    }
  }

  /// Hapus cache (misal saat logout)
  void clear() { 
    _followers.clear();
    _following.clear();
    _errors.clear();
    _loadingFollowers.clear();
    _loadingFollowing.clear();
    notifyListeners();
  }
}