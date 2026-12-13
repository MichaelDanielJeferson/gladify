import 'dart:convert';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:http/http.dart' as http;
import '../../core/config.dart';
import '../user_config/sessions_service.dart';

class LikeService {
  final SessionService _sessionService = SessionService();

  Future<void> like(String videoId) => _send(videoId, isLike: true);
  Future<void> unlike(String videoId) => _send(videoId, isLike: false);

  Uri _buildUri(String videoId) {
    final path = Video.likeEndpoint.replaceFirst(
      '{videoId}',
      Uri.encodeComponent(videoId.trim()),
    );
    return Uri.parse('${Video.videoUrl}$path');
  }

  Future<http.Response> _request(
    Uri uri,
    String accessToken, {
    required bool isLike,
  }) {
    final headers = {
      'Accept': 'application/json',
      'Authorization': 'Bearer $accessToken',
    };
    final future = isLike
        ? http.post(uri, headers: headers)
        : http.delete(uri, headers: headers);
    return future.timeout(const Duration(seconds: 10));
  }

  Future<void> _send(String videoId, {required bool isLike}) async {
    final id = videoId.trim();
    if (id.isEmpty) throw Exception('Video ID tidak valid.');

    // 1. Cek token dulu. Jika expired, SessionService otomatis
    //    refresh token dan menyimpannya ke local storage.
    await _sessionService.ensureValidSession();

    var accessToken = await _sessionService.getAccessToken();
    if (accessToken == null) {
      throw Exception('Access token tidak ditemukan. Silakan login kembali.');
    }

    final uri = _buildUri(id);
    var response = await _request(uri, accessToken, isLike: isLike);

    // 2. Pengaman: jika token expired di antara pengecekan dan request,
    //    refresh lalu coba ulang satu kali.
    if (response.statusCode == 401) {
      await _sessionService.refreshToken();
      accessToken = await _sessionService.getAccessToken();
      if (accessToken == null) {
        throw Exception('Access token tidak ditemukan. Silakan login kembali.');
      }
      response = await _request(uri, accessToken, isLike: isLike);
    }

    if (kDebugMode) {
      print('${isLike ? "LIKE" : "UNLIKE"} [$id] '
          'status: ${response.statusCode} body: ${response.body}');
    }

    if (response.statusCode == 401) {
      throw Exception('Sesi berakhir. Silakan login kembali.');
    }
    if (response.statusCode == 403) {
      throw Exception('Akses ditolak (403).');
    }
    if (response.statusCode == 404) {
      throw Exception('Video tidak ditemukan.');
    }
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(
        'Gagal ${isLike ? "menyukai" : "membatalkan suka"} video '
        '(${response.statusCode}).',
      );
    }

    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic> && decoded['status'] != 'success') {
        throw Exception(decoded['message']?.toString() ?? 'Request like gagal.');
      }
    } on FormatException {
      throw Exception('Response server tidak valid.');
    }
  }
}