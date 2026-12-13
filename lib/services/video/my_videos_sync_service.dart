import 'dart:async';
import 'my_videos_session.dart';
import '../user_config/sessions_service.dart';
import '../user/user_service.dart';
import 'video_by_userid_service.dart';
import 'liked_videos_service.dart';

class MyVideosSyncService {
  MyVideosSyncService._();
  static final MyVideosSyncService instance = MyVideosSyncService._();
  static const int _limit = 50;
  static const int _maxPages = 20;
  final SessionService _sessionService = SessionService();
  final UserService _userService = UserService();
  final VideoByUseridService _videoService = VideoByUseridService();
  final LikedVideosService _likedService = LikedVideosService();
  final MyVideosSession _session = MyVideosSession.instance;

  Future<void>? _running;
  Future<void>? _runningLiked;

  /// Dipanggil saat aplikasi dibuka: video milik sendiri + video yang disukai (paralel).
  Future<void> bootstrap() async {
    await Future.wait([
      _sync(force: false),
      _syncLiked(force: false),
    ]);
  }

  /// Refresh hanya video milik sendiri (dipakai setelah upload).
  Future<void> refresh() => _sync(force: true);

  /// Refresh hanya video yang disukai.
  Future<void> refreshLiked() => _syncLiked(force: true);

  Future<void> _sync({required bool force}) {
    final running = _running;
    if (running != null) return running;
    final future = _doSync(force: force);
    _running = future;
    return future.whenComplete(() => _running = null);
  }

  Future<void> _syncLiked({required bool force}) {
    final running = _runningLiked;
    if (running != null) return running;
    final future = _doSyncLiked(force: force);
    _runningLiked = future;
    return future.whenComplete(() => _runningLiked = null);
  }

  Future<String?> _readUserId() async {
    String? userId = await _userService.getUserId();
    if (userId == null || userId.trim().isEmpty) {
      userId = await _sessionService.getUserId();
    }
    if (userId == null || userId.trim().isEmpty) return null;
    return userId.trim();
  }

  Future<void> _doSync({required bool force}) async {
    try {
      final cleanUserId = await _readUserId();
      if (cleanUserId == null) {
        print('MY VIDEOS: userId tidak ditemukan (belum login), dilewati');
        return;
      }
      print('MY VIDEOS: userId = $cleanUserId');
      if (!force &&
          _session.belongsToUser(cleanUserId) &&
          _session.isLoaded) {
        print('MY VIDEOS: sudah ada di session, tidak download ulang');
        return;
      }
      print('MY VIDEOS: mulai download di background');
      _session.markLoading(cleanUserId);
      final first = await _videoService.getVideosByUserId(
        userId: cleanUserId,
        page: 1,
        limit: _limit,
      );
      _session.setFirstPage(cleanUserId, first);
      var meta = first.meta;
      var page = 1;
      while (meta.hasNext && page < _maxPages) {
        page++;
        try {
          final next = await _videoService.getVideosByUserId(
            userId: cleanUserId,
            page: page,
            limit: _limit,
          );
          _session.appendPage(next);
          meta = next.meta;
        } catch (e) {
          print('MY VIDEOS: gagal halaman $page: $e');
          break;
        }
      }
      _session.finishLoading();
      print('MY VIDEOS: selesai, total ${_session.videos.length} video');
    } catch (e) {
      print('MY VIDEOS ERROR: $e');
      _session.setError(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _doSyncLiked({required bool force}) async {
    try {
      final cleanUserId = await _readUserId();
      if (cleanUserId == null) {
        print('LIKED VIDEOS: userId tidak ditemukan (belum login), dilewati');
        return;
      }
      if (!force &&
          _session.likedBelongsToUser(cleanUserId) &&
          _session.isLikedLoaded) {
        print('LIKED VIDEOS: sudah ada di session, tidak download ulang');
        return;
      }
      print('LIKED VIDEOS: mulai download di background');
      _session.markLikedLoading(cleanUserId);
      final first = await _likedService.getLikedVideos(page: 1, limit: _limit);
      _session.setLikedFirstPage(cleanUserId, first);
      var meta = first.meta;
      var page = 1;
      while (meta.hasNext && page < _maxPages) {
        page++;
        try {
          final next =
              await _likedService.getLikedVideos(page: page, limit: _limit);
          _session.appendLikedPage(next);
          meta = next.meta;
        } catch (e) {
          print('LIKED VIDEOS: gagal halaman $page: $e');
          break;
        }
      }
      _session.finishLikedLoading();
      print('LIKED VIDEOS: selesai, total ${_session.likedVideos.length} video');
    } catch (e) {
      print('LIKED VIDEOS ERROR: $e');
      _session.setLikedError(e.toString().replaceFirst('Exception: ', ''));
    }
  }
}