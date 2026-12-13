import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/config.dart';
import '../user_config/sessions_service.dart';

class VideoPageMeta {
  final int page;
  final int limit;
  final int totalItems;
  final int totalPages;

  const VideoPageMeta({
    required this.page,
    required this.limit,
    required this.totalItems,
    required this.totalPages,
  });

  bool get hasNext => page < totalPages;

  factory VideoPageMeta.fromJson(Map<String, dynamic>? json, {
    int fallbackPage = 1,
    int fallbackLimit = 20,
  }) {
    int toInt(dynamic v, int fb) =>
        v is num ? v.toInt() : int.tryParse(v?.toString() ?? '') ?? fb;
    return VideoPageMeta(
      page: toInt(json?['page'], fallbackPage),
      limit: toInt(json?['limit'], fallbackLimit),
      totalItems: toInt(json?['totalItems'], 0),
      totalPages: toInt(json?['totalPages'], 0),
    );
  }
}

class VideoByUseridResult {
  final List<Map<String, dynamic>> videos;
  final VideoPageMeta meta;

  const VideoByUseridResult({required this.videos, required this.meta});
}

class VideoByUseridService {
  final SessionService _sessionService;

  VideoByUseridService({SessionService? sessionService})
      : _sessionService = sessionService ?? SessionService();

  /// Ambil video milik [userId] (user mana pun).
  /// Alur: cek token (SessionService) -> request -> jika 401, refresh & ulang 1x.
  Future<VideoByUseridResult> getVideosByUserId({
    required String userId,
    int page = 1,
    int limit = 20,
  }) async {
    final cleanUserId = userId.trim();
    if (cleanUserId.isEmpty) {
      throw Exception('User ID tidak valid.');
    }
    final safePage = page < 1 ? 1 : page;
    final safeLimit = limit.clamp(1, 50);

    print('========================================');
    print('GET VIDEOS BY USER ID: $cleanUserId (page $safePage)');
    print('========================================');

    await _sessionService.ensureValidSession();
    var accessToken = await _sessionService.getAccessToken();
    if (accessToken == null) {
      throw Exception('Access token tidak ditemukan. Silakan login kembali.');
    }

    var response = await _request(
      userId: cleanUserId,
      page: safePage,
      limit: safeLimit,
      accessToken: accessToken,
    );
    print('Videos by user status: ${response.statusCode}');

    if (response.statusCode == 401) {
      print('Access token ditolak, refresh lalu ulangi request...');
      await _sessionService.refreshToken();
      accessToken = await _sessionService.getAccessToken();
      if (accessToken == null) {
        throw Exception('Access token tidak ditemukan. Silakan login kembali.');
      }
      response = await _request(
        userId: cleanUserId,
        page: safePage,
        limit: safeLimit,
        accessToken: accessToken,
      );
      print('Videos by user status (retry): ${response.statusCode}');
    }

    print('VIDEOS BY USER ($cleanUserId) body: '
        '${response.body.length > 600 ? response.body.substring(0, 600) : response.body}');

    if (response.statusCode == 401) {
      throw Exception('Sesi berakhir. Silakan login kembali.');
    }
    if (response.statusCode == 403) {
      throw Exception('Akses ke video ditolak (403).');
    }
    if (response.statusCode == 404) {
      throw Exception('User tidak ditemukan (404).');
    }
    if (response.statusCode != 200) {
      throw Exception('Gagal mengambil video (${response.statusCode}).');
    }

    final decoded = _decodeResponse(response.body);
    if (decoded['status'] != 'success') {
      throw Exception(
        decoded['message']?.toString() ?? 'Gagal mengambil video.',
      );
    }

    final data = decoded['data'];
    if (data is! List) {
      throw Exception('Data video tidak valid.');
    }

    final videos = <Map<String, dynamic>>[];
    for (final item in data) {
      if (item is Map) videos.add(Map<String, dynamic>.from(item));
    }

    final rawMeta = decoded['meta'];
    final meta = VideoPageMeta.fromJson(
      rawMeta is Map ? Map<String, dynamic>.from(rawMeta) : null,
      fallbackPage: safePage,
      fallbackLimit: safeLimit,
    );

    print('Total video diterima: ${videos.length} '
        '(totalItems=${meta.totalItems}, totalPages=${meta.totalPages})');
    return VideoByUseridResult(videos: videos, meta: meta);
  }

  Future<http.Response> _request({
    required String userId,
    required int page,
    required int limit,
    required String accessToken,
  }) async {
    final path = Video.userIdEndpoint
        .replaceAll('{userId}', Uri.encodeComponent(userId));
    final uri = Uri.parse('${Video.videoUrl}$path').replace(
      queryParameters: {
        'page': page.toString(),
        'limit': limit.toString(),
      },
    );
    print('REQUEST VIDEOS BY USER: $uri');

    try {
      return await http.get(
        uri,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
      ).timeout(const Duration(seconds: 15));
    } catch (e) {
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