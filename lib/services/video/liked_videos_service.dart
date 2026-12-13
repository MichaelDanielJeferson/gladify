import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/config.dart';
import '../user_config/sessions_service.dart';
import 'video_by_userid_service.dart'; // VideoPageMeta & VideoByUseridResult

class LikedVideosService {
  final SessionService _sessionService;

  LikedVideosService({SessionService? sessionService})
      : _sessionService = sessionService ?? SessionService();

  /// Ambil video yang disukai user login.
  /// Alur: cek token (SessionService) -> request -> jika 401, refresh & ulang 1x.
  Future<VideoByUseridResult> getLikedVideos({
    int page = 1,
    int limit = 20,
  }) async {
    final safePage = page < 1 ? 1 : page;
    final safeLimit = limit.clamp(1, 50);

    print('========================================');
    print('GET LIKED VIDEOS (page $safePage)');
    print('========================================');

    await _sessionService.ensureValidSession();
    var accessToken = await _sessionService.getAccessToken();
    if (accessToken == null) {
      throw Exception('Access token tidak ditemukan. Silakan login kembali.');
    }

    var response = await _request(
      page: safePage,
      limit: safeLimit,
      accessToken: accessToken,
    );
    print('Liked videos status: ${response.statusCode}');

    if (response.statusCode == 401) {
      print('Access token ditolak, refresh lalu ulangi request...');
      await _sessionService.refreshToken();
      accessToken = await _sessionService.getAccessToken();
      if (accessToken == null) {
        throw Exception('Access token tidak ditemukan. Silakan login kembali.');
      }
      response = await _request(
        page: safePage,
        limit: safeLimit,
        accessToken: accessToken,
      );
      print('Liked videos status (retry): ${response.statusCode}');
    }

    print('LIKED VIDEOS body: '
        '${response.body.length > 600 ? response.body.substring(0, 600) : response.body}');

    if (response.statusCode == 401) {
      throw Exception('Sesi berakhir. Silakan login kembali.');
    }
    if (response.statusCode == 403) {
      throw Exception('Akses ke video ditolak (403).');
    }
    if (response.statusCode != 200) {
      throw Exception('Gagal mengambil video disukai (${response.statusCode}).');
    }

    final decoded = _decodeResponse(response.body);
    if (decoded['status'] != 'success') {
      throw Exception(
        decoded['message']?.toString() ?? 'Gagal mengambil video disukai.',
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

    print('Total liked video diterima: ${videos.length} '
        '(totalItems=${meta.totalItems}, totalPages=${meta.totalPages})');
    return VideoByUseridResult(videos: videos, meta: meta);
  }

  Future<http.Response> _request({
    required int page,
    required int limit,
    required String accessToken,
  }) async {
    final uri = Uri.parse('${Video.videoUrl}${Video.getlikeEndpoint}').replace(
      queryParameters: {
        'page': page.toString(),
        'limit': limit.toString(),
      },
    );
    print('REQUEST LIKED VIDEOS: $uri');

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