// lib/services/explore_service.dart

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/config.dart';
import '../user_config/sessions_service.dart';
import '../../ui/pages/search_page/explore_video.dart';

class ExploreService {
  static const String _cacheKey = 'explore_cache_v1';

  final SessionService _session = SessionService();

  Future<List<ExploreVideo>> fetchExplore({int limit = 20}) async {
    final safeLimit = limit.clamp(1, 20);
    var token = await _session.getAccessToken();

    debugPrint('========== EXPLORE FETCH ==========');
    debugPrint('Token exists: ${token != null && token.trim().isNotEmpty}');
    debugPrint('Token preview: ${token?.substring(0, token.length > 20 ? 20 : token.length)}...');

    var response = await _get(token, safeLimit);
    if (response.statusCode == 401 && token != null) {
      debugPrint('EXPLORE 401 → refresh token');
      await _session.refreshToken();
      token = await _session.getAccessToken();
      response = await _get(token, safeLimit);
    }

    debugPrint('Status: ${response.statusCode}');
    debugPrint('Raw Body:');
    debugPrint(response.body);
    debugPrint('===================================');

    if (response.statusCode != 200) {
      throw Exception('Gagal mengambil explore (${response.statusCode}).');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic> || decoded['status'] != 'success') {
      throw Exception(
        (decoded is Map ? decoded['message']?.toString() : null) ??
            'Response explore tidak valid.',
      );
    }
    final data = decoded['data'];
    if (data is! List) {
      throw Exception('Data explore tidak valid.');
    }

    final videos = data
        .whereType<Map<String, dynamic>>()
        .map(ExploreVideo.fromJson)
        .toList();

    // Debug per-video setelah parsing
    for (final v in videos) {
      debugPrint('[ExploreService] parsed: id=${v.id} '
          'owner=${v.owner.username}(${v.owner.id}) '
          'owner.isFollowed=${v.owner.isFollowed} '
          'isLiked=${v.isLiked}');
    }

    return videos;
  }

  Future<http.Response> _get(String? token, int limit) {
    final uri = Uri.parse('${Video.videoUrl}${Video.exploreEndpoint}')
        .replace(queryParameters: {'limit': limit.toString()});

    return http.get(
      uri,
      headers: {
        'Accept': 'application/json',
        if (token != null && token.isNotEmpty)
          'Authorization': 'Bearer $token',
      },
    ).timeout(const Duration(seconds: 10));
  }

  Future<void> saveCache(List<ExploreVideo> videos) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _cacheKey,
      jsonEncode(videos.map((e) => e.toJson()).toList()),
    );
  }

  Future<List<ExploreVideo>> loadCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_cacheKey);
      if (raw == null || raw.isEmpty) return [];
      final list = jsonDecode(raw);
      if (list is! List) return [];
      final videos = list
          .whereType<Map<String, dynamic>>()
          .map(ExploreVideo.fromJson)
          .toList();
      for (final v in videos) {
        debugPrint('[ExploreService cache] id=${v.id} '
            'owner=${v.owner.username} isFollowed=${v.owner.isFollowed}');
      }
      return videos;
    } catch (_) {
      return [];
    }
  }

  Future<void> clearCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cacheKey);
    debugPrint('[ExploreService] cache cleared');
  }
}