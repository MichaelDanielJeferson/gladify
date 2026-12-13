import 'dart:convert';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:http/http.dart' as http;
import '../../core/config.dart';
import '../user_config/sessions_service.dart';
import 'comments_service.dart';

class RepliesService {
  final SessionService _sessionService = SessionService();
  static const Duration _timeout = Duration(seconds: 15);

  void _log(String msg) {
    if (kDebugMode) print(msg);
  }

  Future<RepliesResponse> getReplies({
    required String commentId,
    int page = 1,
    int limit = 20,
  }) async {
    if (commentId.trim().isEmpty) {
      throw CommentsException('Comment ID tidak valid.');
    }
    if (page < 1) page = 1;
    if (limit < 1) limit = 1;
    if (limit > 50) limit = 50;

    await _sessionService.ensureValidSession();
    final accessToken = await _sessionService.getAccessToken();
    if (accessToken == null || accessToken.trim().isEmpty) {
      throw CommentsLoginRequiredException();
    }

    final uri = Uri.parse(
      '${Comments.commentsUrl}'
      '${Comments.replayEndpoint.replaceAll('{commentId}', commentId.trim())}',
    ).replace(queryParameters: {
      'page': page.toString(),
      'limit': limit.toString(),
    });

    _log('========================================');
    _log('GET REPLIES');
    _log('URL: $uri');
    _log('========================================');

    final response = await http.get(
      uri,
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer ${accessToken.trim()}',
      },
    ).timeout(_timeout);

    _log('GET REPLIES STATUS: ${response.statusCode}');
    _log('GET REPLIES BODY: ${response.body}');

    if (response.statusCode == 404) {
      return RepliesResponse(
        replies: const [],
        meta: CommentsMeta.empty(),
      );
    }
    if (response.statusCode == 401) {
      throw CommentsUnauthorizedException();
    }
    if (response.statusCode == 403) {
      throw CommentsException('Akses balasan ditolak (403).');
    }
    if (response.statusCode != 200) {
      throw CommentsException(
        'Gagal memuat balasan (${response.statusCode}).',
      );
    }

    final decoded = _decodeResponse(response.body);
    if (decoded['status'] != 'success') {
      throw CommentsException(
        decoded['message']?.toString() ?? 'Gagal memuat balasan.',
      );
    }

    final data = decoded['data'];
    if (data is! List) {
      throw CommentsException('Data balasan tidak valid.');
    }

    final replies = data
        .whereType<Map<String, dynamic>>()
        .map((json) => CommentModel.fromJson(json))
        .toList();

    final metaData = decoded['meta'];
    final meta = metaData is Map<String, dynamic>
        ? CommentsMeta.fromJson(metaData)
        : CommentsMeta.empty();

    return RepliesResponse(replies: replies, meta: meta);
  }

  /// POST balasan baru untuk sebuah commentId.
  Future<CommentModel> postReply({
    required String commentId,
    required String text,
  }) async {
    if (commentId.trim().isEmpty) {
      throw CommentsException('Comment ID tidak valid.');
    }
    final trimmedText = text.trim();
    if (trimmedText.isEmpty) {
      throw CommentsException('Balasan tidak boleh kosong.');
    }
    if (trimmedText.length > 2000) {
      throw CommentsException('Balasan maksimal 2000 karakter.');
    }

    await _sessionService.ensureValidSession();
    final accessToken = await _sessionService.getAccessToken();
    if (accessToken == null || accessToken.trim().isEmpty) {
      throw CommentsLoginRequiredException();
    }

    final uri = Uri.parse(
      '${Comments.commentsUrl}'
      '${Comments.replayEndpoint.replaceAll('{commentId}', commentId.trim())}',
    );

    _log('========================================');
    _log('POST REPLY');
    _log('URL: $uri');
    _log('TEXT: $trimmedText');
    _log('========================================');

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer ${accessToken.trim()}',
      },
      body: jsonEncode({'text': trimmedText}),
    ).timeout(_timeout);

    _log('POST REPLY STATUS: ${response.statusCode}');
    _log('POST REPLY BODY: ${response.body}');

    if (response.statusCode == 401) {
      throw CommentsUnauthorizedException();
    }
    if (response.statusCode == 403) {
      throw CommentsException('Akses balasan ditolak (403).');
    }
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw CommentsException(
        'Gagal mengirim balasan (${response.statusCode}).',
      );
    }

    final decoded = _decodeResponse(response.body);
    if (decoded['status'] != 'success') {
      throw CommentsException(
        decoded['message']?.toString() ?? 'Gagal mengirim balasan.',
      );
    }

    final data = decoded['data'];
    if (data is! Map<String, dynamic>) {
      throw CommentsException('Data balasan tidak valid.');
    }

    return CommentModel.fromJson(data);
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
}

class RepliesResponse {
  final List<CommentModel> replies;
  final CommentsMeta meta;

  RepliesResponse({required this.replies, required this.meta});
}