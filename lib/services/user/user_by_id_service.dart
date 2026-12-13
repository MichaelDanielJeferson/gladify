import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/config.dart';
import '../user_config/sessions_service.dart';

class UserByIdResult {
  final String id;
  final String username;
  final String photoUrl;
  final String bio;
  final List<String> links;
  final int followerCount;
  final int followingCount;
  final bool isVerified;
  final String mbtiType;
  final bool isPrivate;

  const UserByIdResult({
    required this.id,
    required this.username,
    required this.photoUrl,
    required this.bio,
    required this.links,
    required this.followerCount,
    required this.followingCount,
    required this.isVerified,
    required this.mbtiType,
    required this.isPrivate,
  });

  factory UserByIdResult.fromJson(Map<String, dynamic> json) {
    int toInt(dynamic v) =>
        v is num ? v.toInt() : int.tryParse(v?.toString() ?? '') ?? 0;
    bool toBool(dynamic v) {
      if (v is bool) return v;
      if (v is num) return v != 0;
      final s = v?.toString().toLowerCase();
      return s == 'true' || s == '1';
    }

    final rawLinks = json['links'];
    final links = <String>[];
    if (rawLinks is List) {
      for (final item in rawLinks) {
        if (item != null) {
          final link = item.toString().trim();
          if (link.isNotEmpty) links.add(link);
        }
      }
    }

    // Backend memakai snake_case; tetap toleran terhadap camelCase.
    return UserByIdResult(
      id: json['id']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      photoUrl: (json['photo_url'] ?? json['photoUrl'])?.toString() ?? '',
      bio: json['bio']?.toString() ?? '',
      links: links,
      followerCount: toInt(json['follower_count'] ?? json['followerCount']),
      followingCount:
          toInt(json['following_count'] ?? json['followingCount']),
      isVerified: toBool(json['is_verified'] ?? json['isVerified']),
      mbtiType: (json['mbti_type'] ?? json['mbtiType'])?.toString() ?? '',
      isPrivate: toBool(json['is_private'] ?? json['isPrivate']),
    );
  }
}

class UserByIdService {
  final SessionService _sessionService;

  UserByIdService({SessionService? sessionService})
      : _sessionService = sessionService ?? SessionService();

  /// GET /api/users/{id}
  /// Alur: ensureValidSession -> request -> jika 401, refresh & ulang 1x.
  Future<UserByIdResult> getUserById(String userId) async {
    final cleanUserId = userId.trim();
    if (cleanUserId.isEmpty) {
      throw Exception('User ID tidak valid.');
    }

    await _sessionService.ensureValidSession();
    var accessToken = await _sessionService.getAccessToken();
    if (accessToken == null) {
      throw Exception('Access token tidak ditemukan. Silakan login kembali.');
    }

    var response = await _request(cleanUserId, accessToken);

    if (response.statusCode == 401) {
      await _sessionService.refreshToken();
      accessToken = await _sessionService.getAccessToken();
      if (accessToken == null) {
        throw Exception('Access token tidak ditemukan. Silakan login kembali.');
      }
      response = await _request(cleanUserId, accessToken);
    }

    if (response.statusCode == 401) {
      throw Exception('Sesi berakhir. Silakan login kembali.');
    }
    if (response.statusCode == 403) {
      throw Exception('Akses ke user ditolak (403).');
    }
    if (response.statusCode == 404) {
      throw Exception('User tidak ditemukan (404).');
    }
    if (response.statusCode != 200) {
      throw Exception('Gagal mengambil user (${response.statusCode}).');
    }

    final decoded = _decodeResponse(response.body);
    if (decoded['status'] != 'success') {
      throw Exception(
        decoded['message']?.toString() ?? 'Gagal mengambil user.',
      );
    }
    final data = decoded['data'];
    if (data is! Map) {
      throw Exception('Data user tidak valid.');
    }
    return UserByIdResult.fromJson(Map<String, dynamic>.from(data));
  }

  Future<http.Response> _request(String userId, String accessToken) async {
    final path =
        User.userIdEndpoint.replaceAll('{id}', Uri.encodeComponent(userId));
    final uri = Uri.parse('${User.userUrl}$path');
    try {
      return await http.get(
        uri,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
      ).timeout(const Duration(seconds: 15));
    } catch (_) {
      throw Exception('Tidak dapat terhubung ke server.');
    }
  }

  Map<String, dynamic> _decodeResponse(String body) {
    try {
      final json = jsonDecode(body);
      if (json is! Map<String, dynamic>) throw Exception();
      return json;
    } catch (_) {
      throw Exception('Response server tidak valid.');
    }
  }
}