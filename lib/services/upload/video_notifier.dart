import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class VideoNotifier {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static const _id = 7001;
  static const _statusChannelId = 'upload_status';
  static const _statusChannelName = 'Status upload';
  static const _bannerChannelId = 'upload_preparing_banner';
  static const _bannerChannelName = 'Menyiapkan upload';
  static Future<void> init() async {
    await _plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
  }
  static Future<void> preparing() => _plugin.show(
        _id,
        'Menyiapkan video',
        'Memproses video sebelum diunggah...',
        const NotificationDetails(
          android: AndroidNotificationDetails(
            _bannerChannelId,
            _bannerChannelName,
            channelDescription: 'Notifikasi sementara saat video sedang disiapkan untuk diunggah',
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
        'Memublikasikan video',
        'Sebentar lagi selesai...',
        const NotificationDetails(
          android: AndroidNotificationDetails(
            _statusChannelId,
            _statusChannelName,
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
  static Future<void> success() => _plugin.show(
        _id,
        'Video berhasil dipublish',
        'Videomu sudah tayang.',
        const NotificationDetails(
          android: AndroidNotificationDetails(
            _statusChannelId,
            _statusChannelName,
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
      );
  static Future<void> failed(String message) => _plugin.show(
        _id,
        'Upload gagal',
        '$message Ketuk untuk mencoba lagi.',
        const NotificationDetails(
          android: AndroidNotificationDetails(
            _statusChannelId,
            _statusChannelName,
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
      );
  static Future<void> clear() => _plugin.cancel(_id);
}