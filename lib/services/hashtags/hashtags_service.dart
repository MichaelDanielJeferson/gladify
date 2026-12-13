import 'dart:convert';
import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
import 'package:http/http.dart' as http;
import '../../core/config.dart';
import '../user_config/sessions_service.dart';

class HashtagsService {
  final SessionService _sessionService = SessionService();

  Future<List<HashtagItem>> fetchHashtags({String? q, int limit = 20}) async {
    try {
      await _sessionService.ensureValidSession();
      final accessToken = await _sessionService.getAccessToken();
      if (accessToken == null || accessToken.trim().isEmpty) {
        if (kDebugMode) {
          debugPrint('HashtagsService: access token kosong.');
        }
        return [];
      }
      final safeLimit = limit.clamp(1, 50);
      final uri = Uri.parse(
        '${Hashtags.hashtagsUrl}${Hashtags.tagsEndpoint}',
      ).replace(
        queryParameters: <String, String>{
          if (q != null && q.trim().isNotEmpty) 'q': q.trim(),
          'limit': '$safeLimit',
        },
      );
      final response = await http.get(
        uri,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer ${accessToken.trim()}',
        },
      ).timeout(const Duration(seconds: 10));
      if (kDebugMode) {
        debugPrint('HashtagsService GET $uri -> ${response.statusCode}');
      }
      if (response.statusCode != 200) {
        return [];
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic> || decoded['status'] != 'success') {
        return [];
      }
      final data = decoded['data'];
      if (data is! List) return [];
      return data
          .whereType<Map<String, dynamic>>()
          .map(HashtagItem.fromJson)
          .where((item) => item.tag.isNotEmpty)
          .toList();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('HashtagsService error: $e');
      }
      return [];
    }
  }
}

class HashtagItem {
  final String tag;
  final int usageCount;

  const HashtagItem({required this.tag, required this.usageCount});

  factory HashtagItem.fromJson(Map<String, dynamic> json) {
    final rawTag = (json['tag'] ?? '').toString().trim();
    final normalized = rawTag.startsWith('#') ? rawTag.substring(1) : rawTag;
    final rawCount = json['usageCount'];
    final count = rawCount is int
        ? rawCount
        : int.tryParse(rawCount?.toString() ?? '') ?? 0;
    return HashtagItem(tag: normalized, usageCount: count);
  }

  String get displayTag => '#$tag';

  String get formattedUsage {
    if (usageCount >= 1000) {
      final k = usageCount / 1000;
      final s = k == k.roundToDouble()
          ? k.toStringAsFixed(0)
          : k.toStringAsFixed(1);
      return '${s}k';
    }
    return '$usageCount';
  }
}