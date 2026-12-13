import 'dart:convert';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:http/http.dart' as http;
import '../../core/config.dart';
import '../user_config/sessions_service.dart';
import 'comments_session.dart';

class CommentsService {
  final SessionService _sessionService = SessionService();
  static const Duration _timeout = Duration(seconds: 15);

  void _log(String msg) {
    if (kDebugMode) print(msg);
  }

  Future<CommentsResponse> getComments({
    required String videoId,
    int page = 1,
    int limit = 20,
    bool forceRefresh = false,
  }) async {
    if (videoId.trim().isEmpty) {
      throw CommentsException('Video ID tidak valid.');
    }
    if (!forceRefresh && page == 1) {
      final cached = CommentsSession.instance.get(videoId);
      if (cached != null) {
        _log('========================================');
        _log('GET COMMENTS — DARI SESSION CACHE');
        _log('VideoId: ${videoId.trim()}');
        _log('Cached count: ${cached.comments.length}');
        _log('========================================');
        return CommentsResponse(
          comments: cached.comments,
          meta: cached.meta,
        );
      }
    }
    await _sessionService.ensureValidSession();
    final accessToken = await _sessionService.getAccessToken();
    if (accessToken == null || accessToken.trim().isEmpty) {
      throw CommentsLoginRequiredException();
    }
    final uri = Uri.parse(
      '${Comments.commentsUrl}${Comments.getpostEndpoint.replaceAll('{videoId}', videoId.trim())}',
    ).replace(queryParameters: {
      'page': page.toString(),
      'limit': limit.toString(),
    });
    _log('========================================');
    _log('GET COMMENTS');
    _log('URL: $uri');
    _log('========================================');
    final response = await http.get(
      uri,
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer ${accessToken.trim()}',
      },
    ).timeout(_timeout);
    _log('GET COMMENTS STATUS: ${response.statusCode}');
    _log('GET COMMENTS BODY: ${response.body}');
    if (response.statusCode == 404) {
      final empty = CommentsResponse(
        comments: const [],
        meta: CommentsMeta.empty(),
      );
      if (page == 1) {
        CommentsSession.instance.save(
          videoId: videoId,
          comments: empty.comments,
          meta: empty.meta,
          page: 1,
          totalPages: 1,
        );
      }
      return empty;
    }
    if (response.statusCode == 401) {
      throw CommentsUnauthorizedException();
    }
    if (response.statusCode == 403) {
      throw CommentsException('Akses komentar ditolak (403).');
    }
    if (response.statusCode != 200) {
      throw CommentsException(
        'Gagal memuat komentar (${response.statusCode}).',
      );
    }
    final decoded = _decodeResponse(response.body);
    if (decoded['status'] != 'success') {
      throw CommentsException(
        decoded['message']?.toString() ?? 'Gagal memuat komentar.',
      );
    }
    final data = decoded['data'];
    if (data is! List) {
      throw CommentsException('Data komentar tidak valid.');
    }
    final comments = data
        .whereType<Map<String, dynamic>>()
        .map((json) => CommentModel.fromJson(json))
        .toList();
    final metaData = decoded['meta'];
    final meta = metaData is Map<String, dynamic>
        ? CommentsMeta.fromJson(metaData)
        : CommentsMeta.empty();
    if (page == 1) {
      CommentsSession.instance.save(
        videoId: videoId,
        comments: comments,
        meta: meta,
        page: meta.page,
        totalPages: meta.totalPages,
      );
    }
    return CommentsResponse(comments: comments, meta: meta);
  }

  Future<CommentModel> postComment({
    required String videoId,
    required String text,
  }) async {
    if (videoId.trim().isEmpty) {
      throw CommentsException('Video ID tidak valid.');
    }
    final trimmedText = text.trim();
    if (trimmedText.isEmpty) {
      throw CommentsException('Komentar tidak boleh kosong.');
    }
    if (trimmedText.length > 2000) {
      throw CommentsException('Komentar maksimal 2000 karakter.');
    }
    await _sessionService.ensureValidSession();
    final accessToken = await _sessionService.getAccessToken();
    if (accessToken == null || accessToken.trim().isEmpty) {
      throw CommentsLoginRequiredException();
    }
    final uri = Uri.parse(
      '${Comments.commentsUrl}${Comments.getpostEndpoint.replaceAll('{videoId}', videoId.trim())}',
    );
    _log('========================================');
    _log('POST COMMENT');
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
    _log('POST COMMENT STATUS: ${response.statusCode}');
    _log('POST COMMENT BODY: ${response.body}');
    if (response.statusCode == 401) {
      throw CommentsUnauthorizedException();
    }
    if (response.statusCode == 403) {
      throw CommentsException('Akses komentar ditolak (403).');
    }
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw CommentsException(
        'Gagal mengirim komentar (${response.statusCode}).',
      );
    }
    final decoded = _decodeResponse(response.body);
    if (decoded['status'] != 'success') {
      throw CommentsException(
        decoded['message']?.toString() ?? 'Gagal mengirim komentar.',
      );
    }
    final data = decoded['data'];
    if (data is! Map<String, dynamic>) {
      throw CommentsException('Data komentar tidak valid.');
    }
    final newComment = CommentModel.fromJson(data);
    CommentsSession.instance.insertComment(
      videoId: videoId,
      comment: newComment,
    );
    return newComment;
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

class CommentsResponse {
  final List<CommentModel> comments;
  final CommentsMeta meta;

  CommentsResponse({required this.comments, required this.meta});
}

class CommentsMeta {
  final int page;
  final int limit;
  final int totalItems;
  final int totalPages;

  CommentsMeta({
    required this.page,
    required this.limit,
    required this.totalItems,
    required this.totalPages,
  });

  factory CommentsMeta.empty() => CommentsMeta(
        page: 1,
        limit: 20,
        totalItems: 0,
        totalPages: 1,
      );

  factory CommentsMeta.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic v, int fallback) {
      if (v is int) return v;
      if (v is num) return v.toInt();
      return int.tryParse(v?.toString() ?? '') ?? fallback;
    }

    return CommentsMeta(
      page: parseInt(json['page'], 1),
      limit: parseInt(json['limit'], 20),
      totalItems: parseInt(json['totalItems'], 0),
      totalPages: parseInt(json['totalPages'], 1),
    );
  }
}

class CommentModel {
  final String id;
  final String text;
  final int likeCount;
  final bool isLike; // status like user yang login
  final int replyCount;
  final CommentAuthor author;

  CommentModel({
    required this.id,
    required this.text,
    required this.likeCount,
    required this.isLike,
    required this.replyCount,
    required this.author,
  });

  factory CommentModel.fromJson(Map<String, dynamic> json) {
    final authorData = json['author'];
    final author = authorData is Map<String, dynamic>
        ? CommentAuthor.fromJson(authorData)
        : CommentAuthor.empty();

    return CommentModel(
      id: json['id']?.toString() ?? '',
      text: json['text']?.toString() ?? '',
      likeCount: _toInt(json['likeCount']),
      isLike: _toBool(json['isLike']),
      replyCount: _toInt(json['replyCount']),
      author: author,
    );
  }

  CommentModel copyWith({
    String? id,
    String? text,
    int? likeCount,
    bool? isLike,
    int? replyCount,
    CommentAuthor? author,
  }) {
    return CommentModel(
      id: id ?? this.id,
      text: text ?? this.text,
      likeCount: likeCount ?? this.likeCount,
      isLike: isLike ?? this.isLike,
      replyCount: replyCount ?? this.replyCount,
      author: author ?? this.author,
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static bool _toBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    final s = value?.toString().toLowerCase().trim();
    return s == 'true' || s == '1';
  }
}

class CommentAuthor {
  final String id;
  final String username;
  final String photoUrl;

  CommentAuthor({
    required this.id,
    required this.username,
    required this.photoUrl,
  });

  factory CommentAuthor.fromJson(Map<String, dynamic> json) {
    return CommentAuthor(
      id: json['id']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      photoUrl: json['photoUrl']?.toString() ?? '',
    );
  }

  factory CommentAuthor.empty() =>
      CommentAuthor(id: '', username: '', photoUrl: '');
}

class CommentsException implements Exception {
  final String message;
  CommentsException(this.message);
  @override
  String toString() => message;
}

class CommentsUnauthorizedException implements Exception {
  @override
  String toString() => 'CommentsUnauthorizedException';
}

class CommentsLoginRequiredException implements Exception {
  @override
  String toString() => 'Login diperlukan untuk melihat komentar.';
}