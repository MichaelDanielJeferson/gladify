import 'dart:convert';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:http/http.dart' as http;
import '../../core/config.dart';
import '../user_config/sessions_service.dart';
import 'comments_service.dart';

/// Service untuk like / unlike komentar.
/// - `isLike == false` → POST   (tambah like)
/// - `isLike == true`  → DELETE (batalkan like)
class LikeOrUnlikeService {
  final SessionService _sessionService = SessionService();
  static const Duration _timeout = Duration(seconds: 15);

  void _log(String msg) {
    if (kDebugMode) print(msg);
  }

  /// Toggle like komentar berdasarkan status `isLike` saat ini.
  ///
  /// [currentIsLike] = status like saat ini (dari server/cache).
  /// Return: [CommentLikeResult] berisi isLike & likeCount terbaru dari server.
  Future<CommentLikeResult> toggleLike({
    required String commentId,
    required bool currentIsLike,
  }) async {
    if (commentId.trim().isEmpty) {
      throw CommentsException('Comment ID tidak valid.');
    }

    // 1) Pastikan session valid (refresh token jika perlu, simpan ke storage).
    await _sessionService.ensureValidSession();

    final accessToken = await _sessionService.getAccessToken();
    if (accessToken == null || accessToken.trim().isEmpty) {
      throw CommentsLoginRequiredException();
    }

    final uri = Uri.parse(
      '${Comments.commentsUrl}${Comments.likeorUnlikeEndpoint.replaceAll('{commentId}', commentId.trim())}',
    );
    final headers = {
      'Accept': 'application/json',
      'Authorization': 'Bearer ${accessToken.trim()}',
    };

    _log('========================================');
    _log('COMMENT LIKE TOGGLE');
    _log('commentId: ${commentId.trim()}');
    _log('currentIsLike: $currentIsLike → ${currentIsLike ? 'DELETE' : 'POST'}');
    _log('URL: $uri');
    _log('========================================');

    late http.Response response;
    try {
      if (currentIsLike) {
        response = await http.delete(uri, headers: headers).timeout(_timeout);
      } else {
        response = await http.post(uri, headers: headers).timeout(_timeout);
      }
    } catch (e) {
      throw CommentsException(
        'Tidak dapat terhubung ke server. Periksa koneksi Anda.',
      );
    }

    _log('COMMENT LIKE STATUS: ${response.statusCode}');
    _log('COMMENT LIKE BODY: ${response.body}');

    if (response.statusCode == 401) {
      throw CommentsUnauthorizedException();
    }
    if (response.statusCode == 403) {
      throw CommentsException('Akses like komentar ditolak (403).');
    }
    if (response.statusCode == 404) {
      throw CommentsException('Komentar tidak ditemukan.');
    }
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw CommentsException(
        'Gagal memproses like (${response.statusCode}).',
      );
    }

    final decoded = _decodeResponse(response.body);
    if (decoded['status'] != 'success') {
      throw CommentsException(
        decoded['message']?.toString() ?? 'Gagal memproses like.',
      );
    }

    final data = decoded['data'];
    if (data is! Map<String, dynamic>) {
      throw CommentsException('Data like tidak valid.');
    }

    final newIsLike = _toBool(data['isLike']);
    final newLikeCount = _toInt(data['likeCount']);

    return CommentLikeResult(
      isLike: newIsLike,
      likeCount: newLikeCount,
    );
  }

  Map<String, dynamic> _decodeResponse(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) {
        throw CommentsException('Response server tidak valid.');
      }
      return decoded;
    } catch (e) {
      if (e is CommentsException) rethrow;
      throw CommentsException('Response server tidak valid.');
    }
  }

  int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  bool _toBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    final s = value?.toString().toLowerCase().trim();
    return s == 'true' || s == '1';
  }
}

/// Hasil toggle like dari server.
class CommentLikeResult {
  final bool isLike;
  final int likeCount;

  CommentLikeResult({
    required this.isLike,
    required this.likeCount,
  });
}