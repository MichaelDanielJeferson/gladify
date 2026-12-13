// lib/services/upload/portfolio_notifier.dart
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'upload_service.dart';
import '../portfolio/post_portfolio_service.dart';
import '../portfolio/portfolio_session.dart';
import '../portfolio/get_portfolio_service.dart';
import '../user/user_service.dart';

class PortfolioNotifier {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static const _id = 7101;

  static const _statusChannelId = 'portfolio_upload_status_v2';
  static const _statusChannelName = 'Status upload portofolio';
  static const _bannerChannelId = 'portfolio_upload_preparing_v2';
  static const _bannerChannelName = 'Menyiapkan portofolio';

  static int _lastPercent = -1;
  static DateTime _lastUpdate = DateTime.fromMillisecondsSinceEpoch(0);

  static Future<void> preparing() => _plugin.show(
        _id,
        'Menyiapkan portofolio',
        'Memproses dokumen PDF sebelum diunggah...',
        const NotificationDetails(
          android: AndroidNotificationDetails(
            _bannerChannelId,
            _bannerChannelName,
            channelDescription:
                'Notifikasi sementara saat PDF disiapkan untuk diunggah',
            importance: Importance.max,
            priority: Priority.high,
            ongoing: false,
            autoCancel: true,
            onlyAlertOnce: false,
            visibility: NotificationVisibility.public,
            timeoutAfter: 4000,
            enableVibration: true,
            playSound: false,
          ),
        ),
      );

  static Future<void> publishing() => _plugin.show(
        _id,
        'Mengunggah portofolio',
        'Menyimpan portofoliomu...',
        const NotificationDetails(
          android: AndroidNotificationDetails(
            _statusChannelId,
            _statusChannelName,
            channelDescription: 'Status proses upload portofolio',
            importance: Importance.low,
            priority: Priority.low,
            ongoing: true,
            autoCancel: false,
            showProgress: true,
            indeterminate: true,
            onlyAlertOnce: true,
          ),
        ),
      );

  static Future<void> publishingWithProgress(int percent) async {
    final now = DateTime.now();
    final deltaPercent = (percent - _lastPercent).abs();
    final elapsedMs = now.difference(_lastUpdate).inMilliseconds;
    final shouldSend =
        percent == 0 || percent == 100 || deltaPercent >= 5 || elapsedMs >= 100;
    if (!shouldSend) return;
    _lastPercent = percent;
    _lastUpdate = now;
    await _plugin.show(
      _id,
      'Mengunggah portofolio',
      'Dokumenmu sedang diunggah... $percent/100',
      NotificationDetails(
        android: AndroidNotificationDetails(
          _statusChannelId,
          _statusChannelName,
          channelDescription: 'Status proses upload portofolio',
          importance: Importance.low,
          priority: Priority.low,
          ongoing: true,
          autoCancel: false,
          showProgress: true,
          indeterminate: false,
          progress: percent,
          maxProgress: 100,
          onlyAlertOnce: true,
        ),
      ),
    );
  }

  static Future<void> success() => _plugin.show(
        _id,
        'Portofolio berhasil diunggah',
        'Portofoliomu sudah tersimpan.',
        const NotificationDetails(
          android: AndroidNotificationDetails(
            _statusChannelId,
            _statusChannelName,
            importance: Importance.high,
            priority: Priority.high,
            autoCancel: true,
          ),
        ),
      );

  static Future<void> failed(String message) => _plugin.show(
        _id,
        'Upload portofolio gagal',
        '$message Ketuk untuk mencoba lagi.',
        const NotificationDetails(
          android: AndroidNotificationDetails(
            _statusChannelId,
            _statusChannelName,
            importance: Importance.high,
            priority: Priority.high,
            autoCancel: true,
          ),
        ),
      );

  static Future<void> clear() => _plugin.cancel(_id);

  /// Upload PDF + (opsional) thumbnail, buat portfolio, lalu append ke
  /// PortfolioSession supaya langsung muncul di `_buildBtnPort`.
  ///
  /// [onComplete] menerima `PortfolioItem?` — konsisten dengan
  /// `PostPortfolioService.createPortfolio(...)` yang juga return
  /// `PortfolioItem`.
  static Future<void> startPortfolioUpload({
    required File file,
    required String jobTitle,
    required String description,
    File? thumbnailFile,
    void Function(bool success, PortfolioItem? item, String? error)?
        onComplete,
  }) async {
    final uploadService = UploadService();
    final portfolioService = PostPortfolioService();
    _lastPercent = -1;
    _lastUpdate = DateTime.fromMillisecondsSinceEpoch(0);

    try {
      // Ambil userId di awal supaya bisa dipakai untuk append session.
      String? userId;
      try {
        userId = await UserService().getUserId();
      } catch (_) {}

      await preparing();

      // 1) Upload PDF (category DOCUMENT).
      final uploadedUrl = await uploadService.uploadFile(
        file: file,
        category: 'DOCUMENT',
        onProgress: (progress) {
          final percent = (progress * 100).clamp(0, 100).toInt();
          publishingWithProgress(percent);
        },
      );
      if (uploadedUrl.isEmpty) {
        throw Exception('URL file kosong dari server.');
      }

      // 2) Upload thumbnail (opsional).
      String? uploadedThumbUrl;
      if (thumbnailFile != null && await thumbnailFile.exists()) {
        try {
          uploadedThumbUrl = await uploadService.uploadFile(
            file: thumbnailFile,
            category: 'PHOTO',
          );
        } catch (e) {
          if (kDebugMode) {
            debugPrint('UPLOAD THUMBNAIL GAGAL (lanjut tanpa thumbnail): $e');
          }
          uploadedThumbUrl = null;
        }
      }

      await publishingWithProgress(100);
      await publishing();

      // 3) Buat portfolio di backend — return PortfolioItem (bukan Map).
      final PortfolioItem item = await portfolioService.createPortfolio(
        fileUrl: uploadedUrl,
        jobTitle: jobTitle,
        description: description,
        thumbnailPortfolio: uploadedThumbUrl,
      );

      // 4) Append ke session supaya UI langsung update.
      final ownerId = (userId ?? '').trim();
      if (ownerId.isNotEmpty) {
        PortfolioSession.instance.addItem(item, forOwnerId: ownerId);
        // Fire-and-forget: sinkronkan ulang agar meta & countView akurat.
        // ignore: discarded_futures
        PortfolioSession.instance.reloadFromServer(ownerId);
      } else {
        PortfolioSession.instance.addItem(item);
      }

      if (kDebugMode) {
        debugPrint('PORTFOLIO CREATED (background): '
            'id=${item.id}, fileUrl=${item.fileUrl}, '
            'thumb=${item.thumbnailUrl}, '
            'views=${item.countViewPortfolio}');
      }

      await success();
      // ✅ item bertipe PortfolioItem → sesuai signature onComplete.
      onComplete?.call(true, item, null);
    } catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      if (kDebugMode) {
        debugPrint('UPLOAD PORTFOLIO ERROR (background): $msg');
      }
      await failed(msg);
      onComplete?.call(false, null, msg);
    }
  }
}