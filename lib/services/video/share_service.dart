// // lib/services/video/share_service.dart
// import 'dart:convert';
// import 'package:flutter/foundation.dart' show kDebugMode;
// import 'package:http/http.dart' as http;
// import '../../core/config.dart';
// import '../user_config/sessions_service.dart';

// class ShareService {
//   final SessionService _sessionService = SessionService();

//   void _log(String msg) {
//     if (kDebugMode) print(msg);
//   }

//   /// Memanggil endpoint share dengan penanganan session/token otomatis.
//   /// [videoId] wajib diisi (UUID).
//   Future<String> shareVideo(String videoId) async {
//     final id = videoId.trim();
//     if (id.isEmpty) {
//       throw Exception('Video ID tidak valid.');
//     }

//     _log('========================================');
//     _log('SHARE VIDEO');
//     _log('========================================');
//     _log('Video ID: $id');

//     // Pastikan session valid (token aktif / refresh otomatis jika expired).
//     await _sessionService.ensureValidSession();

//     final accessToken = await _sessionService.getAccessToken();
//     if (accessToken == null || accessToken.trim().isEmpty) {
//       throw Exception('Access token tidak ditemukan. Silakan login kembali.');
//     }

//     try {
//       return await _performShare(
//         videoId: id,
//         accessToken: accessToken,
//       );
//     } on _ShareUnauthorizedException {
//       _log('========================================');
//       _log('SHARE MENDAPAT 401');
//       _log('Melakukan refresh token...');
//       _log('========================================');
//       // Token ditolak di tengah jalan → refresh lalu coba sekali lagi.
//       await _sessionService.refreshToken();
//       final newAccessToken = await _sessionService.getAccessToken();
//       if (newAccessToken == null || newAccessToken.trim().isEmpty) {
//         throw Exception('Access token baru tidak ditemukan setelah refresh.');
//       }
//       return await _performShare(
//         videoId: id,
//         accessToken: newAccessToken,
//       );
//     }
//   }

//   Future<String> _performShare({
//     required String videoId,
//     required String accessToken,
//   }) async {
//     final uri = Uri.parse(
//       '${Video.videoUrl}${Video.shareEndpoint.replaceAll('{videoId}', videoId)}',
//     );

//     _log('========================================');
//     _log('REQUEST SHARE');
//     _log('========================================');
//     _log('URL: $uri');

//     final response = await http.post(
//       uri,
//       headers: {
//         'Accept': 'application/json',
//         'Content-Type': 'application/json',
//         'Authorization': 'Bearer ${accessToken.trim()}',
//       },
//     ).timeout(const Duration(seconds: 15));

//     _log('========================================');
//     _log('SHARE RESPONSE');
//     _log('========================================');
//     _log('Status Code: ${response.statusCode}');
//     _log('Response Body: ${response.body}');
//     _log('========================================');

//     if (response.statusCode == 401) {
//       throw _ShareUnauthorizedException();
//     }
//     if (response.statusCode == 403) {
//       throw Exception('Akses share ditolak oleh server (403).');
//     }
//     if (response.statusCode == 404) {
//       throw Exception('Video tidak ditemukan.');
//     }
//     if (response.statusCode != 200 && response.statusCode != 201) {
//       throw Exception('Gagal membagikan video (${response.statusCode}).');
//     }

//     final decoded = _decodeResponse(response.body);
//     if (decoded['status'] != 'success') {
//       throw Exception(
//         decoded['message']?.toString() ?? 'Gagal membagikan video.',
//       );
//     }

//     final data = decoded['data'];
//     if (data is! Map<String, dynamic>) {
//       throw Exception('Data share tidak valid.');
//     }
//     final shareLink = data['shareLink']?.toString();
//     if (shareLink == null || shareLink.trim().isEmpty) {
//       throw Exception('Share link tidak ditemukan.');
//     }

//     _log('Share link: ${shareLink.trim()}');
//     return shareLink.trim();
//   }

//   Map<String, dynamic> _decodeResponse(String body) {
//     try {
//       final decoded = jsonDecode(body);
//       if (decoded is! Map<String, dynamic>) {
//         throw Exception();
//       }
//       return decoded;
//     } catch (_) {
//       throw Exception('Response server tidak valid.');
//     }
//   }
// }

// class _ShareUnauthorizedException implements Exception {
//   @override
//   String toString() => 'ShareUnauthorizedException';
// }









import 'dart:convert';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:http/http.dart' as http;
import '../../core/config.dart';
import '../user_config/sessions_service.dart';

class ShareService {
  final SessionService _sessionService = SessionService();

  void _log(String msg) {
    if (kDebugMode) print(msg);
  }

  Future<String> shareVideo(String videoId) async {
    final id = videoId.trim();
    if (id.isEmpty) {
      throw Exception('Video ID tidak valid.');
    }

    _log('========================================');
    _log('SHARE VIDEO');
    _log('========================================');
    _log('Video ID: $id');

    await _sessionService.ensureValidSession();

    final accessToken = await _sessionService.getAccessToken();
    if (accessToken == null || accessToken.trim().isEmpty) {
      throw Exception('Access token tidak ditemukan. Silakan login kembali.');
    }

    try {
      return await _performShare(
        videoId: id,
        accessToken: accessToken,
      );
    } on _ShareUnauthorizedException {
      _log('========================================');
      _log('SHARE MENDAPAT 401');
      _log('Melakukan refresh token...');
      _log('========================================');
      await _sessionService.refreshToken();
      final newAccessToken = await _sessionService.getAccessToken();
      if (newAccessToken == null || newAccessToken.trim().isEmpty) {
        throw Exception('Access token baru tidak ditemukan setelah refresh.');
      }
      return await _performShare(
        videoId: id,
        accessToken: newAccessToken,
      );
    }
  }

  Future<String> _performShare({
    required String videoId,
    required String accessToken,
  }) async {
    final uri = Uri.parse(
      '${Video.videoUrl}${Video.shareEndpoint.replaceAll('{videoId}', videoId)}',
    );

    _log('========================================');
    _log('REQUEST SHARE');
    _log('========================================');
    _log('URL: $uri');

    final response = await http.post(
      uri,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${accessToken.trim()}',
      },
    ).timeout(const Duration(seconds: 15));

    _log('========================================');
    _log('SHARE RESPONSE');
    _log('========================================');
    _log('Status Code: ${response.statusCode}');
    _log('Response Body: ${response.body}');
    _log('========================================');

    if (response.statusCode == 401) {
      throw _ShareUnauthorizedException();
    }
    if (response.statusCode == 403) {
      throw Exception('Akses share ditolak oleh server (403).');
    }
    if (response.statusCode == 404) {
      throw Exception('Video tidak ditemukan.');
    }
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Gagal membagikan video (${response.statusCode}).');
    }

    final decoded = _decodeResponse(response.body);
    if (decoded['status'] != 'success') {
      throw Exception(
        decoded['message']?.toString() ?? 'Gagal membagikan video.',
      );
    }

    final data = decoded['data'];
    if (data is! Map<String, dynamic>) {
      throw Exception('Data share tidak valid.');
    }
    final shareLink = data['shareLink']?.toString();
    if (shareLink == null || shareLink.trim().isEmpty) {
      throw Exception('Share link tidak ditemukan.');
    }

    _log('Share link: ${shareLink.trim()}');
    return shareLink.trim();
  }

  Map<String, dynamic> _decodeResponse(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) {
        throw Exception();
      }
      return decoded;
    } catch (_) {
      throw Exception('Response server tidak valid.');
    }
  }
}

class _ShareUnauthorizedException implements Exception {
  @override
  String toString() => 'ShareUnauthorizedException';
}