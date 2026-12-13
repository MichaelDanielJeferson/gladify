// // lib/services/video/share_helper.dart
// import 'package:flutter/material.dart';
// import 'package:share_plus/share_plus.dart';
// import 'share_service.dart';

// class ShareHelper {
//   static final ShareService _shareService = ShareService();

//   /// Menjalankan alur share lengkap:
//   /// 1. Panggil API untuk dapat shareLink (dengan auto refresh token).
//   /// 2. Buka native share sheet.
//   ///
//   /// [ownerUsername] & [description] dipakai sebagai teks pendamping link.
//   /// Return `true` jika share sheet berhasil dibuka.
//   static Future<bool> shareVideo(
//     BuildContext context, {
//     required String videoId,
//     String? ownerUsername,
//     String? description,
//   }) async {
//     final messenger = ScaffoldMessenger.of(context);

//     String shareLink;
//     try {
//       shareLink = await _shareService.shareVideo(videoId);
//     } catch (e) {
//       final msg = e.toString().replaceFirst('Exception: ', '');
//       messenger.showSnackBar(SnackBar(content: Text(msg)));
//       return false;
//     }

//     // Bangun teks share.
//     final buffer = StringBuffer();
//     if (description != null && description.trim().isNotEmpty) {
//       buffer.writeln(description.trim());
//     }
//     if (ownerUsername != null && ownerUsername.trim().isNotEmpty) {
//       buffer.writeln('— @${ownerUsername.trim()}');
//     }
//     buffer.writeln(shareLink);
//     final shareText = buffer.toString().trim();

//     try {
//       final result = await Share.share(
//         shareText,
//         subject: 'Gladify Video',
//       );
//       return result.status != ShareResultStatus.dismissed;
//     } catch (e) {
//       messenger.showSnackBar(
//         const SnackBar(content: Text('Gagal membuka menu share.')),
//       );
//       return false;
//     }
//   }
// }









import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class ShareHelper {
  static Future<bool> openShareSheet(
    BuildContext context, {
    required String shareLink,
    String? thumbnailUrl,
    String? videoId,
    String? ownerUsername,
    String? description,
  }) async {
    final messenger = ScaffoldMessenger.of(context);

    final buffer = StringBuffer();
    if (description != null && description.trim().isNotEmpty) {
      buffer.writeln(description.trim());
    }
    if (ownerUsername != null && ownerUsername.trim().isNotEmpty) {
      buffer.writeln('— @${ownerUsername.trim()}');
    }
    buffer.writeln(shareLink);
    final shareText = buffer.toString().trim();

    XFile? imageFile;
    if (thumbnailUrl != null && thumbnailUrl.trim().isNotEmpty) {
      try {
        final response = await http
            .get(Uri.parse(thumbnailUrl.trim()))
            .timeout(const Duration(seconds: 10));
        if (response.statusCode == 200) {
          final tempDir = await getTemporaryDirectory();
          final safeId = (videoId ?? 'video')
              .replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
          final path = '${tempDir.path}/thumb_$safeId.jpg';
          final file = File(path);
          await file.writeAsBytes(response.bodyBytes);
          imageFile = XFile(path);
        }
      } catch (e) {
        debugPrint('[ShareHelper] gagal download thumbnail: $e');
      }
    }

    try {
      ShareResult result;
      if (imageFile != null) {
        result = await Share.shareXFiles(
          [imageFile],
          text: shareText,
          subject: 'Gladify Video',
        );
      } else {
        result = await Share.share(
          shareText,
          subject: 'Gladify Video',
        );
      }
      return result.status != ShareResultStatus.dismissed;
    } catch (e) {
      debugPrint('[ShareHelper] gagal buka share sheet: $e');
      messenger.showSnackBar(
        const SnackBar(content: Text('Gagal membuka menu share.')),
      );
      return false;
    }
  }
}