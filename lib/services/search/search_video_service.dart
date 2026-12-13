import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
import 'package:http/http.dart' as http;
import '../../core/config.dart';
import '../user_config/sessions_service.dart';

class SearchVideoResult {
  final List<Map<String, dynamic>> videos;
  final int page;
  final int limit;
  final int totalItems;
  final int totalPages;

  const SearchVideoResult({
    required this.videos,
    required this.page,
    required this.limit,
    required this.totalItems,
    required this.totalPages,
  });

  bool get hasNext => page < totalPages;

  factory SearchVideoResult.fromJson(Map<String, dynamic> json) {
    int toInt(dynamic v, [int fb = 0]) =>
        v is num ? v.toInt() : int.tryParse(v?.toString() ?? '') ?? fb;

    final rawData = json['data'];
    final videos = <Map<String, dynamic>>[];
    if (rawData is List) {
      for (final item in rawData) {
        if (item is! Map) continue;
        final m = Map<String, dynamic>.from(item);

        // ── Normalisasi: VideoPage membaca 'comment'/'share'/'like',
        //     API mengembalikan 'commentCount'/'shareCount'/'likeCount'.
        m['comment'] = m['comment'] ?? m['commentCount'] ?? 0;
        m['share'] = m['share'] ?? m['shareCount'] ?? 0;
        m['like'] = m['like'] ?? m['likeCount'] ?? 0;

        // Pastikan owner punya field yang dibaca VideoPage.
        final owner = m['owner'];
        if (owner is Map) {
          final o = Map<String, dynamic>.from(owner);
          o['followerCount'] =
              o['followerCount'] ?? o['follower_count'] ?? 0;
          o['followingCount'] =
              o['followingCount'] ?? o['following_count'] ?? 0;
          o['isFollowed'] = o['isFollowed'] ?? false;
          o['photoUrl'] = o['photoUrl'] ?? o['photo_url'] ?? '';
          m['owner'] = o;
        }

        videos.add(m);
      }
    }

    final rawMeta = json['meta'];
    final meta = rawMeta is Map ? Map<String, dynamic>.from(rawMeta) : {};

    return SearchVideoResult(
      videos: videos,
      page: toInt(meta['page'], 1),
      limit: toInt(meta['limit'], 20),
      totalItems: toInt(meta['totalItems'], 0),
      totalPages: toInt(meta['totalPages'], 0),
    );
  }
}

class SearchVideoService {
  static const Duration _timeout = Duration(seconds: 15);

  final SessionService _sessionService;

  SearchVideoService({SessionService? sessionService})
      : _sessionService = sessionService ?? SessionService();

  Future<SearchVideoResult> searchVideos({
    required String tag,
    int page = 1,
    int limit = 20,
  }) async {
    final cleanTag = tag.trim();
    if (cleanTag.isEmpty) {
      throw Exception('Taggar tidak valid.');
    }
    final safePage = page < 1 ? 1 : page;
    final safeLimit = limit.clamp(1, 50);

    await _sessionService.ensureValidSession();
    var accessToken = await _sessionService.getAccessToken();

    var response = await _request(
      tag: cleanTag,
      page: safePage,
      limit: safeLimit,
      accessToken: accessToken,
    );

    if (response.statusCode == 401) {
      debugPrint('[SearchVideoService] 401 -> refresh & retry');
      try {
        await _sessionService.refreshToken();
      } catch (e) {
        if (kDebugMode) debugPrint('[SearchVideoService] refresh gagal: $e');
        rethrow;
      }
      accessToken = await _sessionService.getAccessToken();
      response = await _request(
        tag: cleanTag,
        page: safePage,
        limit: safeLimit,
        accessToken: accessToken,
      );
    }

    if (response.statusCode == 401) {
      throw Exception('Sesi berakhir. Silakan login kembali.');
    }
    if (response.statusCode == 403) {
      throw Exception('Akses ditolak (403).');
    }
    if (response.statusCode != 200) {
      throw Exception('Gagal memuat video (${response.statusCode}).');
    }

    Map<String, dynamic> decoded;
    try {
      final json = jsonDecode(response.body);
      if (json is! Map<String, dynamic>) throw const FormatException();
      decoded = json;
    } catch (_) {
      throw Exception('Response server tidak valid.');
    }

    if (decoded['status'] != 'success') {
      throw Exception(
        decoded['message']?.toString() ?? 'Gagal memuat video.',
      );
    }

    return SearchVideoResult.fromJson(decoded);
  }

  Future<http.Response> _request({
    required String tag,
    required int page,
    required int limit,
    required String? accessToken,
  }) async {
    final uri = Uri.parse(
      '${Search.searchUrl}${Search.videoEndpoint}',
    ).replace(
      queryParameters: {
        'taggar': tag,
        'page': page.toString(),
        'limit': limit.toString(),
      },
    );
    if (kDebugMode) debugPrint('[SearchVideoService] GET $uri');

    final headers = <String, String>{
      'Accept': 'application/json',
      if (accessToken != null && accessToken.trim().isNotEmpty)
        'Authorization': 'Bearer ${accessToken.trim()}',
    };

    try {
      return await http.get(uri, headers: headers).timeout(_timeout);
    } catch (e) {
      if (kDebugMode) debugPrint('[SearchVideoService] network error: $e');
      throw Exception('Tidak dapat terhubung ke server.');
    }
  }
}