import 'package:flutter/foundation.dart';

class ProfileSession extends ChangeNotifier {
  ProfileSession._internal();
  static final ProfileSession instance = ProfileSession._internal();

  String? _userId;
  String? _photoUrl;
  String? _username;
  String? _bio;
  List<String> _links = [];
  int _followerCount = 0;
  int _followingCount = 0;
  bool _hasProfile = false;
  bool _isSyncing = false;
  String? _syncError;
  DateTime? _lastSyncedAt;

  String? get userId => _userId;
  String get photoUrl => _photoUrl ?? '';
  String get username => _username ?? '';
  String get bio => _bio ?? '';
  List<String> get links => List.unmodifiable(_links);
  int get followerCount => _followerCount;
  int get followingCount => _followingCount;
  bool get hasProfile => _hasProfile;
  bool get isSyncing => _isSyncing;
  String? get syncError => _syncError;
  DateTime? get lastSyncedAt => _lastSyncedAt;

  void markSyncStarted() {
    _isSyncing = true;
    _syncError = null;
    if (!_hasProfile) notifyListeners();
  }

  void markSyncFailed(String message) {
    _isSyncing = false;
    if (_hasProfile) return;
    _syncError = message;
    notifyListeners();
  }

  void setProfile({
    required String userId,
    String? photoUrl,
    String? username,
    String? bio,
    List<String>? links,
    int? followerCount,
    int? followingCount,
  }) {
    final sameUser = _userId == userId;
    _userId = userId;
    _photoUrl = photoUrl;
    _username = username;
    _bio = bio;
    _links = List<String>.from(links ?? []);
    _followerCount = followerCount ?? (sameUser ? _followerCount : 0);
    _followingCount = followingCount ?? (sameUser ? _followingCount : 0);
    _hasProfile = true;
    _isSyncing = false;
    _syncError = null;
    _lastSyncedAt = DateTime.now();
    notifyListeners();
  }

  bool syncFromServer({
    required String userId,
    String? photoUrl,
    String? username,
    String? bio,
    List<String>? links,
    int? followerCount,
    int? followingCount,
  }) {
    if (!belongsToUser(userId)) {
      setProfile(
        userId: userId,
        photoUrl: photoUrl,
        username: username,
        bio: bio,
        links: links,
        followerCount: followerCount,
        followingCount: followingCount,
      );
      return true;
    }

    bool changed = false;

    if (_photoUrl != photoUrl) {
      _photoUrl = photoUrl;
      changed = true;
    }
    if (_username != username) {
      _username = username;
      changed = true;
    }
    if (_bio != bio) {
      _bio = bio;
      changed = true;
    }
    if (links != null && !listEquals(_links, links)) {
      _links = List<String>.from(links);
      changed = true;
    }
    if (followerCount != null && _followerCount != followerCount) {
      _followerCount = followerCount;
      changed = true;
    }
    if (followingCount != null && _followingCount != followingCount) {
      _followingCount = followingCount;
      changed = true;
    }

    _isSyncing = false;
    _syncError = null;
    _lastSyncedAt = DateTime.now();

    if (changed) notifyListeners();
    return changed;
  }

  void adjustFollowingCount(int delta) {
    if (!_hasProfile) return;
    final value = _followingCount + delta;
    _followingCount = value < 0 ? 0 : value;
    notifyListeners();
  }

  void updatePhotoUrl(String? photoUrl) {
    _photoUrl = photoUrl;
    notifyListeners();
  }

  void updateUsername(String username) {
    _username = username;
    notifyListeners();
  }

  void updateBio(String bio) {
    _bio = bio;
    notifyListeners();
  }

  void updateLinks(List<String> links) {
    _links = List<String>.from(links);
    notifyListeners();
  }

  void updateProfile({
    String? photoUrl,
    String? username,
    String? bio,
    List<String>? links,
  }) {
    if (photoUrl != null) {
      _photoUrl = photoUrl;
    }
    if (username != null) {
      _username = username;
    }
    if (bio != null) {
      _bio = bio;
    }
    if (links != null) {
      _links = List<String>.from(links);
    }
    notifyListeners();
  }

  bool belongsToUser(String userId) {
    return _hasProfile && _userId == userId;
  }

  void clear() {
    _userId = null;
    _photoUrl = null;
    _username = null;
    _bio = null;
    _links = [];
    _followerCount = 0;
    _followingCount = 0;
    _hasProfile = false;
    _isSyncing = false;
    _syncError = null;
    _lastSyncedAt = null;
    notifyListeners();
  }
}