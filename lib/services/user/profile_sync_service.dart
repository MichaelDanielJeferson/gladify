import 'profile_session.dart';
import '../user_config/sessions_service.dart';
import '../user/user_service.dart';

class ProfileSyncService {
  ProfileSyncService._();
  static final ProfileSyncService instance = ProfileSyncService._();

  final SessionService _sessionService = SessionService();
  final UserService _userService = UserService();

  Future<bool>? _inFlight;

  Future<void> bootstrap({
    Duration timeout = const Duration(seconds: 5),
  }) async {
    try {
      await syncIfLoggedIn().timeout(timeout, onTimeout: () => false);
    } catch (_) {}
  }

  Future<void> refreshSilently({
    Duration minInterval = const Duration(seconds: 30),
  }) async {
    if (!await _sessionService.isLoggedIn()) return;
    final session = ProfileSession.instance;
    final last = session.lastSyncedAt;
    if (session.hasProfile &&
        last != null &&
        DateTime.now().difference(last) < minInterval) {
      return;
    }
    await sync(force: true);
  }

  Future<bool> syncIfLoggedIn({bool force = false}) async {
    if (!await _sessionService.isLoggedIn()) return false;
    return sync(force: force);
  }

  Future<bool> sync({bool force = false}) {
    final running = _inFlight;
    if (running != null) return running;
    final future = _run(force);
    _inFlight = future;
    future.whenComplete(() => _inFlight = null);
    return future;
  }

  Future<bool> _run(bool force) async {
    final session = ProfileSession.instance;
    try {
      final userId = await _userService.getUserId();
      if (userId == null || userId.trim().isEmpty) {
        session.markSyncFailed('User ID tidak ditemukan. Silakan login kembali.');
        return false;
      }
      final cleanUserId = userId.trim();
      if (!force && session.belongsToUser(cleanUserId)) {
        return true; 
      }
      if (session.hasProfile && !session.belongsToUser(cleanUserId)) {
        session.clear();
      }
      session.markSyncStarted();
      print('SYNC PROFILE (force: $force)');
      await _sessionService.ensureValidSession();
      final user = await _userService.getCurrentUser();
      print('PROFILE KEYS DARI BACKEND: ${user.keys.toList()}');
      final links = <String>[];
      final rawLinks = user['links'];
      if (rawLinks is List) {
        for (final item in rawLinks) {
          if (item != null) {
            final link = item.toString().trim();
            if (link.isNotEmpty) links.add(link);
          }
        }
      }
      final followerCount = _readInt(user, const [
        'followerCount',
        'follower_count',
        'followersCount',
        'followers_count',
      ]);
      final followingCount = _readInt(user, const [
        'followingCount',
        'following_count',
        'followingsCount',
        'followings_count',
      ]);
      print('followerCount dari backend : $followerCount');
      print('followingCount dari backend: $followingCount');
      final changed = session.syncFromServer(
        userId: cleanUserId,
        photoUrl: user['photo_url']?.toString(),
        username: user['username']?.toString(),
        bio: user['bio']?.toString(),
        links: links,
        followerCount: followerCount,
        followingCount: followingCount,
      );
      print(changed ? 'PROFILE DIPERBARUI di ProfileSession' : 'PROFILE SAMA DENGAN BACKEND');
      return true;
    } catch (e) {
      print('SYNC PROFILE ERROR: $e');
      session.markSyncFailed(e.toString().replaceFirst('Exception: ', ''));
      return session.hasProfile;
    }
  }

  int? _readInt(Map<String, dynamic> map, List<String> keys) {
    for (final key in keys) {
      if (!map.containsKey(key)) continue;
      final v = map[key];
      if (v is int) return v;
      if (v is num) return v.toInt();
      final parsed = int.tryParse(v?.toString() ?? '');
      if (parsed != null) return parsed;
    }
    return null;
  }
}