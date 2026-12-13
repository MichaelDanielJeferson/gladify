import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:background_downloader/background_downloader.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/config.dart';
import '../services/user_config/sessions_service.dart';
import '../services/upload/video_notifier.dart';
import '../services/video/video_service.dart';

enum UploadStage { thumbnail, video, publishing, done, failed }

class UploadJob {
  final String id;
  final String videoPath;
  final String thumbnailPath;
  final String description;
  final List<String> tags;
  final int width, height, duration;

  UploadStage stage;
  UploadStage? failedAt;
  String? thumbnailUrl;
  String? videoUrl;
  String? error;
  double stageProgress = 0;
  bool retried401 = false;

  UploadJob({
    required this.id,
    required this.videoPath,
    required this.thumbnailPath,
    required this.description,
    required this.tags,
    required this.width,
    required this.height,
    required this.duration,
    this.stage = UploadStage.thumbnail,
    this.failedAt,
    this.thumbnailUrl,
    this.videoUrl,
    this.error,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'videoPath': videoPath,
        'thumbnailPath': thumbnailPath,
        'description': description,
        'tags': tags,
        'width': width,
        'height': height,
        'duration': duration,
        'stage': stage.name,
        'failedAt': failedAt?.name,
        'thumbnailUrl': thumbnailUrl,
        'videoUrl': videoUrl,
        'error': error,
      };

  factory UploadJob.fromJson(Map<String, dynamic> j) => UploadJob(
        id: j['id'],
        videoPath: j['videoPath'],
        thumbnailPath: j['thumbnailPath'],
        description: j['description'],
        tags: List<String>.from(j['tags'] ?? []),
        width: j['width'],
        height: j['height'],
        duration: j['duration'],
        stage: UploadStage.values.byName(j['stage']),
        failedAt: j['failedAt'] == null
            ? null
            : UploadStage.values.byName(j['failedAt']),
        thumbnailUrl: j['thumbnailUrl'],
        videoUrl: j['videoUrl'],
        error: j['error'],
      );
}

class UploadQueueProvider extends ChangeNotifier {
  static const _prefsKey = 'upload_jobs';
  static const _thumbGroup = 'upload_thumb';
  static const _videoGroup = 'upload_video';
  final SessionService _session = SessionService();
  final VideoService _videoService = VideoService();
  final Map<String, UploadJob> _jobs = {};
  Future<void> Function()? onPublished;
  bool get hasActiveJob => _jobs.isNotEmpty;
  String _taskId(String jobId, bool isThumb) => '$jobId|${isThumb ? 'thumb' : 'video'}';

  Future<void> init() async {
    await VideoNotifier.init();
    await FileDownloader().configure(
      androidConfig: [(Config.runInForegroundIfFileLargerThan, 1)],
    );
    for (final g in [_thumbGroup, _videoGroup]) {
      FileDownloader().configureNotificationForGroup(
        g,
        running: const TaskNotification('Mengunggah video', '{progress}'),
        progressBar: true,
      );
      FileDownloader().registerCallbacks(
        group: g,
        taskStatusCallback: _onStatus,
        taskProgressCallback: _onProgress,
      );
    }
    await FileDownloader().trackTasks();
    await _loadJobs();
    await FileDownloader().resumeFromBackground();
    await Future.delayed(const Duration(seconds: 1));
    for (final job in _jobs.values.toList()) {
      if (job.stage == UploadStage.failed) {
        await retry(job.id); 
      } else {
        await _continue(job);
      }
    }
    notifyListeners();
  }

  Future<void> _continue(UploadJob job) async {
    switch (job.stage) {
      case UploadStage.thumbnail:
      case UploadStage.video:
        final isThumb = job.stage == UploadStage.thumbnail;
        final running = await FileDownloader().taskForId(_taskId(job.id, isThumb));
        if (running == null) _startUpload(job);
        break;
      case UploadStage.publishing:
        VideoNotifier.publishing();
        _publish(job);
        break;
      default:
        break;
    }
  }

  Future<void> enqueue({
    required File videoFile,
    required Uint8List thumbnail,
    required String description,
    required List<String> tags,
    required int width,
    required int height,
    required int duration,
  }) async {
    VideoNotifier.preparing();
    try {
      await FileDownloader().permissions.request(PermissionType.notifications);
      final base = await getApplicationSupportDirectory();
      final dir = Directory(p.join(base.path, 'pending_uploads'));
      await dir.create(recursive: true);
      final id = DateTime.now().millisecondsSinceEpoch.toString();
      final videoCopy = await videoFile.copy(p.join(dir.path, '$id${p.extension(videoFile.path)}'));
      final thumbFile = File(p.join(dir.path, '$id.jpg'));
      await thumbFile.writeAsBytes(thumbnail);
      final job = UploadJob(
        id: id,
        videoPath: videoCopy.path,
        thumbnailPath: thumbFile.path,
        description: description,
        tags: tags,
        width: width,
        height: height,
        duration: duration,
      );
      _jobs[id] = job;
      await _saveJobs();
      notifyListeners();
      VideoNotifier.clear();
      _startUpload(job);
    } catch (e) {
      debugPrint('ENQUEUE ERROR: $e');
      VideoNotifier.failed(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _startUpload(UploadJob job) async {
    try {
      await _session.ensureValidSession();
      final token = await _session.getAccessToken();
      if (token == null || token.isEmpty) {
        throw Exception('Token tidak ditemukan. Silakan login kembali.');
      }
      final isThumb = job.stage == UploadStage.thumbnail;
      final path = isThumb ? job.thumbnailPath : job.videoPath;
      final (baseDir, dir, name) = await Task.split(filePath: path);
      final url = Uri.parse(Upload.uploadUrl)
          .replace(queryParameters: {'category': isThumb ? 'PHOTO' : 'VIDEO'})
          .toString();
      final task = UploadTask(
        taskId: _taskId(job.id, isThumb),
        url: url,
        filename: name,
        directory: dir,
        baseDirectory: baseDir,
        fileField: 'file',
        mimeType: isThumb
            ? 'image/jpeg'
            : (path.toLowerCase().endsWith('.mov')
                ? 'video/quicktime'
                : 'video/mp4'),
        headers: {
          'Authorization': 'Bearer ${token.trim()}',
          'Accept': 'application/json',
        },
        group: isThumb ? _thumbGroup : _videoGroup,
        updates: Updates.statusAndProgress,
        retries: 5,
        requiresWiFi: false,
      );
      job.stageProgress = 0;
      final ok = await FileDownloader().enqueue(task);
      if (!ok) throw Exception('Gagal memulai upload.');
    } catch (e) {
      _fail(job, e);
    }
  }

  Future<void> _onStatus(TaskStatusUpdate u) async {
    final parts = u.task.taskId.split('|');
    if (parts.length != 2) return;
    final job = _jobs[parts[0]];
    if (job == null) return;
    final isThumb = parts[1] == 'thumb';
    if (isThumb && job.stage != UploadStage.thumbnail) return;
    if (!isThumb && job.stage != UploadStage.video) return;
    switch (u.status) {
      case TaskStatus.complete:
        final code = u.responseStatusCode ?? 0;
        if (code == 401) {
          await _handle401(job);
          return;
        }
        if (code != 0 && (code < 200 || code >= 300)) {
          _fail(job, 'Upload gagal ($code).');
          return;
        }
        final url = _parseUrl(u.responseBody);
        if (url == null) {
          _fail(job, 'Respons upload tidak valid.');
          return;
        }
        if (isThumb) {
          job.thumbnailUrl = url;
          job.stage = UploadStage.video;
          job.stageProgress = 0;
          job.retried401 = false;
          await _saveJobs();
          notifyListeners();
          _startUpload(job);
        } else {
          job.videoUrl = url;
          job.stage = UploadStage.publishing;
          job.stageProgress = 1;
          await _saveJobs();
          notifyListeners();
          VideoNotifier.publishing();
          _publish(job);
        }
        break;
      case TaskStatus.failed:
        if (u.responseStatusCode == 401) {
          await _handle401(job);
        } else {
          _fail(
            job,
            u.exception?.description ?? (u.responseStatusCode != null
                    ? 'Upload gagal (${u.responseStatusCode}).'
                    : 'Jaringan bermasalah.'),
          );
        }
        break;
      case TaskStatus.notFound:
        _fail(job, 'Server upload tidak ditemukan (404).');
        break;
      default:
        break;
    }
  }

  Future<void> _handle401(UploadJob job) async {
    if (job.retried401) {
      _fail(job, 'Sesi tidak valid. Silakan login kembali.');
      return;
    }
    job.retried401 = true;
    try {
      await _session.refreshToken();
      _startUpload(job);
    } catch (e) {
      _fail(job, e);
    }
  }

  void _onProgress(TaskProgressUpdate u) {
    if (u.progress < 0) return;
    final job = _jobs[u.task.taskId.split('|').first];
    if (job == null) return;
    job.stageProgress = u.progress;
    notifyListeners();
  }

  String? _parseUrl(String? body) {
    if (body == null || body.isEmpty) return null;
    try {
      final d = jsonDecode(body);
      final url = d?['data']?['url'];
      if (d?['status'] == 'success' && url is String && url.trim().isNotEmpty) {
        return url.trim();
      }
    } catch (_) {}
    return null;
  }

  Future<void> _publish(UploadJob job) async {
    try {
      final ok = await _videoService.createVideo(
        videoUrl: job.videoUrl!,
        thumbnailUrl: job.thumbnailUrl!,
        description: job.description,
        tags: job.tags,
        width: job.width,
        height: job.height,
        duration: job.duration,
      );
      if (!ok) throw Exception('Gagal publish video.');
      job.stage = UploadStage.done;
      notifyListeners();
      VideoNotifier.success();
      await _deleteFiles(job);
      try {
        await onPublished?.call();
      } catch (e) {
        debugPrint('Gagal refresh feed: $e');
      }
      _jobs.remove(job.id);
      await _saveJobs();
      notifyListeners();
    } catch (e) {
      _fail(job, e);
    }
  }

  Future<void> retryFailed() async {
    for (final job in _jobs.values.toList()) {
      if (job.stage == UploadStage.failed) await retry(job.id);
    }
  }

  Future<void> retry(String jobId) async {
    final job = _jobs[jobId];
    if (job == null || job.stage != UploadStage.failed) return;
    VideoNotifier.clear();
    job.stage = job.failedAt ?? UploadStage.thumbnail;
    job.failedAt = null;
    job.error = null;
    job.retried401 = false;
    await _saveJobs();
    notifyListeners();
    await _continue(job);
  }

  Future<void> cancel(String jobId) async {
    final job = _jobs.remove(jobId);
    if (job == null) return;
    VideoNotifier.clear();
    await FileDownloader().cancelTasksWithIds([_taskId(job.id, true), _taskId(job.id, false)]);
    await _deleteFiles(job);
    await _saveJobs();
    notifyListeners();
  }

  void _fail(UploadJob job, Object e) {
    debugPrint('UPLOAD JOB ERROR: $e');
    if (job.stage != UploadStage.failed) job.failedAt = job.stage;
    job.stage = UploadStage.failed;
    job.error = e.toString().replaceFirst('Exception: ', '');
    VideoNotifier.failed(job.error!);
    _saveJobs();
    notifyListeners();
  }

  Future<void> _deleteFiles(UploadJob job) async {
    for (final path in [job.videoPath, job.thumbnailPath]) {
      try {
        final f = File(path);
        if (await f.exists()) await f.delete();
      } catch (_) {}
    }
  }

  Future<void> _saveJobs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _prefsKey,
      _jobs.values.map((j) => jsonEncode(j.toJson())).toList(),
    );
  }

  Future<void> _loadJobs() async {
    final prefs = await SharedPreferences.getInstance();
    for (final s in prefs.getStringList(_prefsKey) ?? []) {
      try {
        final j = UploadJob.fromJson(jsonDecode(s));
        _jobs[j.id] = j;
      } catch (_) {}
    }
  }
}