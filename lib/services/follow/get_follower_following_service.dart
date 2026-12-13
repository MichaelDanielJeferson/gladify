// lib/services/follow/get_follower_following_service.dart
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/config.dart';
import '../user_config/sessions_service.dart';

class FollowerFollowingResult {
  final List<Map<String, dynamic>> items;
  final int page;
  final int limit;
  final int totalItems;
  final int totalPages;

  const FollowerFollowingResult({
    required this.items,
    required this.page,
    required this.limit,
    required this.totalItems,
    required this.totalPages,
  });

  factory FollowerFollowingResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final meta = json['meta'] is Map
        ? Map<String, dynamic>.from(json['meta'] as Map)
        : <String, dynamic>{};

    final items = <Map<String, dynamic>>[];
    if (data is List) {
      for (final item in data) {
        if (item is Map<String, dynamic>) {
          items.add({
            'id': item['id']?.toString() ?? '',
            'username': item['username']?.toString() ?? '',
            'photo_url': item['photo_url']?.toString() ?? '',
            'bio': item['bio']?.toString() ?? '',
          });
        }
      }
    }

    return FollowerFollowingResult(
      items: items,
      page: (meta['page'] as num?)?.toInt() ?? 1,
      limit: (meta['limit'] as num?)?.toInt() ?? 20,
      totalItems: (meta['totalItems'] as num?)?.toInt() ?? items.length,
      totalPages: (meta['totalPages'] as num?)?.toInt() ?? 1,
    );
  }

  bool get hasMore => page < totalPages;
}

class GetFollowerFollowingService {
  final SessionService _sessionService = SessionService();

  /// GET /follows/{userId}/followers
  Future<FollowerFollowingResult> fetchFollowers({
    required String userId,
    int page = 1,
    int limit = 20,
  }) {
    return _fetch(
      endpoint: Follow.followerEndpoint, // '/{userId}/followers'
      userId: userId,
      page: page,
      limit: limit,
    );
  }

  /// GET /follows/{userId}/following
  Future<FollowerFollowingResult> fetchFollowing({
    required String userId,
    int page = 1,
    int limit = 20,
  }) {
    return _fetch(
      endpoint: Follow.followingEndpoint, // '/{userId}/following'
      userId: userId,
      page: page,
      limit: limit,
    );
  }

  Future<FollowerFollowingResult> _fetch({
    required String endpoint,
    required String userId,
    required int page,
    required int limit,
  }) async {
    if (userId.trim().isEmpty) {
      throw Exception('User ID tidak valid.');
    }

    // 1) Pastikan session/token valid (auto refresh jika expired)
    await _sessionService.ensureValidSession();

    final token = await _sessionService.getAccessToken();
    if (token == null || token.isEmpty) {
      throw Exception('Access token tidak ditemukan. Silakan login kembali.');
    }

    // 2) Bangun URL: base followUrl + path userId + query page/limit
    final safeLimit = limit.clamp(1, 50);
    final safePage = page < 1 ? 1 : page;

    final path = endpoint.replaceFirst('{userId}', userId.trim());
    final uri = Uri.parse('${Follow.followUrl}$path').replace(
      queryParameters: {
        'page': safePage.toString(),
        'limit': safeLimit.toString(),
      },
    );

    final http.Response response;
    try {
      response = await http.get(
        uri,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 15));
    } catch (_) {
      throw Exception('Tidak dapat terhubung ke server. Periksa koneksi Anda.');
    }

    // 3) Tangani token expired (401) -> refresh lalu ulangi sekali
    if (response.statusCode == 401) {
      await _sessionService.refreshToken();
      final newToken = await _sessionService.getAccessToken();
      if (newToken == null || newToken.isEmpty) {
        throw Exception('Sesi berakhir. Silakan login kembali.');
      }
      final retry = await http.get(
        uri,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $newToken',
        },
      ).timeout(const Duration(seconds: 15));
      return _parse(retry);
    }

    return _parse(response);
  }

  FollowerFollowingResult _parse(http.Response response) {
    if (response.statusCode == 403) {
      throw Exception('Akses ditolak oleh server (403).');
    }
    if (response.statusCode != 200) {
      throw Exception('Gagal memuat data (${response.statusCode}).');
    }

    Map<String, dynamic> decoded;
    try {
      final json = jsonDecode(response.body);
      if (json is! Map<String, dynamic>) throw Exception();
      decoded = json;
    } catch (_) {
      throw Exception('Response server tidak valid.');
    }

    if (decoded['status'] != 'success') {
      throw Exception(decoded['message']?.toString() ?? 'Gagal memuat data.');
    }

    return FollowerFollowingResult.fromJson(decoded);
  }
}