import 'visitor_videos_session.dart';
import 'video_by_userid_service.dart';

class VisitorVideosSyncService {
  VisitorVideosSyncService._();
  static final VisitorVideosSyncService instance = VisitorVideosSyncService._();

  static const int _limit = 50;
  static const int _maxPages = 20;

  final VideoByUseridService _videoService = VideoByUseridService();
  final VisitorVideosSession _session = VisitorVideosSession.instance;

  Future<void>? _running;
  String? _runningOwnerId;

  /// [force] = true untuk pull-to-refresh / tombol Coba Lagi.
  Future<void> load(String ownerId, {bool force = false}) {
    final id = ownerId.trim();
    if (id.isEmpty) return Future.value();

    // Request untuk owner yang sama sedang berjalan -> pakai yang itu.
    if (_running != null && _runningOwnerId == id) return _running!;

    // Owner sama dan data sudah ada -> tidak download ulang.
    if (!force && _session.belongsToOwner(id) && _session.isLoaded) {
      return Future.value();
    }

    _runningOwnerId = id;
    final future = _doSync(id).whenComplete(() {
      if (_runningOwnerId == id) {
        _running = null;
        _runningOwnerId = null;
      }
    });
    _running = future;
    return future;
  }

  Future<void> _doSync(String id) async {
    try {
      print('VISITOR VIDEOS: mulai download ownerId = $id');
      _session.markLoading(id); // sinkron: data owner lama dihapus di sini

      final first = await _videoService.getVideosByUserId(
        userId: id,
        page: 1,
        limit: _limit,
      );
      if (_session.ownerId != id) return; // owner sudah berganti
      _session.setFirstPage(id, first);

      var meta = first.meta;
      var page = 1;
      while (meta.hasNext && page < _maxPages) {
        page++;
        try {
          final next = await _videoService.getVideosByUserId(
            userId: id,
            page: page,
            limit: _limit,
          );
          if (_session.ownerId != id) return;
          _session.appendPage(next);
          meta = next.meta;
        } catch (e) {
          print('VISITOR VIDEOS: gagal halaman $page: $e');
          break;
        }
      }

      if (_session.ownerId != id) return;
      _session.finishLoading();
      print('VISITOR VIDEOS: selesai, total ${_session.videos.length} video');
    } catch (e) {
      print('VISITOR VIDEOS ERROR: $e');
      if (_session.ownerId != id) return;
      _session.setError(e.toString().replaceFirst('Exception: ', ''));
    }
  }
}