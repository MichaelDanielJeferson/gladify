import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:video_pool/video_pool.dart';
import 'download_manager.dart';

class VideoPlaybackResolver {
  final DownloadManager _downloadManager;

  VideoPlaybackResolver({DownloadManager? downloadManager})
      : _downloadManager = downloadManager ?? DownloadManager.instance;

  /// Bangun URL file yang valid untuk media_kit.
  /// media_kit butuh `file://` prefix, bukan raw path.
  String _fileUrl(String path) {
    if (path.startsWith('file://')) return path;
    // Pastikan path diawali '/' sebelum ditambah prefix.
    final normalized = path.startsWith('/') ? path : '/$path';
    return 'file://$normalized';
  }

  Future<VideoSource> resolve(Map<String, dynamic> item) async {
    final videoUrl = item['video']?.toString() ?? '';
    final thumbnailUrl = item['thumbnail']?.toString();

    if (videoUrl.isEmpty) {
      return VideoSource(
        url: '',
        type: VideoSourceType.network,
        thumbnailUrl: thumbnailUrl,
      );
    }

    final localPath = await _downloadManager.findCompletedFile(videoUrl);
    if (localPath != null && await File(localPath).exists()) {
      final fileUrl = _fileUrl(localPath);
      debugPrint('[Resolver] Pakai file lokal: $fileUrl');
      return VideoSource(
        url: fileUrl,
        type: VideoSourceType.network, // <-- pakai network, tapi URL file://
        thumbnailUrl: thumbnailUrl,
      );
    }

    debugPrint('[Resolver] Pakai network: $videoUrl');
    return VideoSource(
      url: videoUrl,
      type: VideoSourceType.network,
      thumbnailUrl: thumbnailUrl,
    );
  }

  Future<List<VideoSource>> resolveAll(
    List<Map<String, dynamic>> items,
  ) async {
    final result = <VideoSource>[];
    for (final item in items) {
      result.add(await resolve(item));
    }
    return result;
  }

  /// Return path lokal mentah (tanpa prefix) untuk dipakai switch source.
  Future<String?> waitUntilReady(
    String videoUrl, {
    Duration timeout = const Duration(seconds: 30),
    void Function(double progress)? onProgress,
  }) async {
    if (videoUrl.isEmpty) return null;

    final existing = await _downloadManager.findCompletedFile(videoUrl);
    if (existing != null && await File(existing).exists()) {
      return existing;
    }

    if (!_downloadManager.isDownloading(videoUrl)) {
      return null;
    }

    final completer = Completer<String?>();
    StreamSubscription<DownloadEvent>? sub;

    sub = _downloadManager.progressStream(videoUrl).listen((event) {
      onProgress?.call(event.progress);
      if (event.isCompleted) {
        sub?.cancel();
        if (!completer.isCompleted) completer.complete(event.localPath);
      } else if (event.isFailed) {
        sub?.cancel();
        if (!completer.isCompleted) completer.complete(null);
      }
    });

    return completer.future.timeout(timeout, onTimeout: () {
      sub?.cancel();
      return null;
    });
  }

  Stream<String> watchDownload(String videoUrl) {
    if (videoUrl.isEmpty) return const Stream.empty();
    return _downloadManager
        .progressStream(videoUrl)
        .where((e) => e.isCompleted && e.localPath != null)
        .map((e) => _fileUrl(e.localPath!));
  }
}