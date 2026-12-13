import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

class DownloadEvent {
  final double progress;
  final bool isCompleted;
  final bool isFailed;
  final String? localPath;

  const DownloadEvent({
    required this.progress,
    this.isCompleted = false,
    this.isFailed = false,
    this.localPath,
  });
}

class DownloadManager {
  DownloadManager._();
  static final DownloadManager instance = DownloadManager._();
  final Dio _dio = Dio();
  final Map<String, DownloadTask> _tasks = {};
  final Map<String, StreamController<DownloadEvent>> _controllers = {};
  bool isDownloading(String url) => _tasks.containsKey(url);

  Future<String?> findCompletedFile(String url) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final safeName = url.hashCode.toString();
      final file = File('${dir.path}/videos/$safeName.mp4');
      if (await file.exists() && await file.length() > 0) {
        return file.path;
      }
    } catch (e) {
      debugPrint('[DownloadManager] findCompletedFile error: $e');
    }
    return null;
  }

  Stream<DownloadEvent> progressStream(String url) {
    return _controllers.putIfAbsent(url, () => StreamController<DownloadEvent>.broadcast()).stream;
  }

  Future<void> download(String url) async {
    if (url.isEmpty) return;
    if (_tasks.containsKey(url)) return;
    final existing = await findCompletedFile(url);
    if (existing != null) {
      _emit(url, DownloadEvent(
        progress: 1.0,
        isCompleted: true,
        localPath: existing,
      ));
      return;
    }
    final dir = await getApplicationDocumentsDirectory();
    final videoDir = Directory('${dir.path}/videos');
    if (!await videoDir.exists()) {
      await videoDir.create(recursive: true);
    }
    final safeName = url.hashCode.toString();
    final savePath = '${videoDir.path}/$safeName.mp4';
    final controller = _controllers.putIfAbsent(
      url,
      () => StreamController<DownloadEvent>.broadcast(),
    );
    final task = DownloadTask(url, savePath, _dio, controller);
    _tasks[url] = task;
    try {
      await task.start();
    } finally {
      _tasks.remove(url);
    }
  }

  void _emit(String url, DownloadEvent event) {
    final controller = _controllers.putIfAbsent(
      url,
      () => StreamController<DownloadEvent>.broadcast(),
    );
    if (!controller.isClosed) {
      controller.add(event);
    }
  }

  Future<void> clear() async {
    for (final c in _controllers.values) {
      if (!c.isClosed) await c.close();
    }
    _controllers.clear();
    _tasks.clear();
  }
}

class DownloadTask {
  final String url;
  final String savePath;
  final Dio dio;
  final StreamController<DownloadEvent> controller;

  DownloadTask(this.url, this.savePath, this.dio, this.controller);

  Future<void> start() async {
    try {
      await dio.download(
        url,
        savePath,
        onReceiveProgress: (received, total) {
          if (total > 0 && !controller.isClosed) {
            controller.add(DownloadEvent(progress: received / total));
          }
        },
      );
      if (!controller.isClosed) {
        controller.add(DownloadEvent(
          progress: 1.0,
          isCompleted: true,
          localPath: savePath,
        ));
      }
    } catch (e) {
      debugPrint('[DownloadTask] gagal unduh $url: $e');
      try {
        final f = File(savePath);
        if (await f.exists()) await f.delete();
      } catch (_) {}
      if (!controller.isClosed) {
        controller.add(const DownloadEvent(progress: 0, isFailed: true));
      }
    }
  }
}