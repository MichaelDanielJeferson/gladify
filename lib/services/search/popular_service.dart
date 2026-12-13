import 'dart:convert';
import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
import 'package:http/http.dart' as http;
import '../../core/config.dart';
import '../user_config/sessions_service.dart';

class PopularTag {
  final String tag;
  final int usageCount;

  const PopularTag({required this.tag, required this.usageCount});

  factory PopularTag.fromJson(Map<String, dynamic> json) {
    return PopularTag(
      tag: (json['tag'] ?? '').toString(),
      usageCount: (json['usageCount'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  String toString() => 'PopularTag(tag: $tag, usageCount: $usageCount)';
}

class PopularService {
  PopularService._();
  static final PopularService instance = PopularService._();

  final SessionService _sessionService = SessionService();

  Future<List<PopularTag>> fetchPopularTags({
    bool forceRefreshToken = false,
  }) async {
    final token = await _ensureToken(forceRefreshToken: forceRefreshToken);
    if (token == null) {
      throw Exception('Access token tidak tersedia. Silakan login kembali.');
    }

    final url = '${Search.searchUrl}${Search.taggarEndpoint}';
    if (kDebugMode) debugPrint('[PopularService] GET $url');

    late http.Response response;
    try {
      response = await http.get(
        Uri.parse(url),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));
    } catch (e) {
      if (kDebugMode) debugPrint('[PopularService] Network error: $e');
      throw Exception('Tidak dapat terhubung ke server.');
    }

    if (kDebugMode) {
      debugPrint('[PopularService] status=${response.statusCode}');
      debugPrint('[PopularService] body=${response.body}');
    }

    if (response.statusCode == 401) {
      if (!forceRefreshToken) {
        return fetchPopularTags(forceRefreshToken: true);
      }
      throw Exception('Token ditolak server setelah refresh.');
    }

    if (response.statusCode == 403) {
      throw Exception('Akses ditolak oleh server (403).');
    }

    if (response.statusCode != 200) {
      throw Exception('Gagal memuat taggar populer (${response.statusCode}).');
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
        decoded['message']?.toString() ?? 'Gagal memuat taggar populer.',
      );
    }

    final data = decoded['data'];
    if (data is! List) {
      throw Exception('Data taggar tidak valid.');
    }

    return data
        .whereType<Map<String, dynamic>>()
        .map(PopularTag.fromJson)
        .where((t) => t.tag.isNotEmpty)
        .toList();
  }

  Future<String?> _ensureToken({required bool forceRefreshToken}) async {
    if (forceRefreshToken) {
      try {
        await _sessionService.refreshToken();
      } catch (e) {
        if (kDebugMode) debugPrint('[PopularService] refresh gagal: $e');
        return null;
      }
    }
    return _sessionService.getAccessToken();
  }
}