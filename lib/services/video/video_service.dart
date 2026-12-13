import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/config.dart';
import '../user_config/sessions_service.dart';

class VideoService {
  final SessionService _sessionService = SessionService();

  Future<bool> createVideo({
    required String videoUrl,
    required String thumbnailUrl,
    required String description,
    required List<String> tags,
    required int width,
    required int height,
    required int duration,
  }) async {
    try {
      print('========================================');
      print('CREATE VIDEO');
      print('========================================');
      final body = {
        'videoUrl': videoUrl,
        'thumbnailUrl': thumbnailUrl,
        'description': description,
        'tags': tags,
        'width': width,
        'height': height,
        'duration': duration,
      };
      print('Endpoint: ${Video.videoUrl}');
      print('Body: ${jsonEncode(body)}');

      await _sessionService.ensureValidSession();
      try {
        return await _performCreateVideo(
          videoUrl: videoUrl,
          thumbnailUrl: thumbnailUrl,
          description: description,
          tags: tags,
          width: width,
          height: height,
          duration: duration,
        );
      } on VideoUnauthorizedException {
        print('========================================');
        print('CREATE VIDEO MENDAPAT 401');
        print('REFRESH TOKEN DAN RETRY');
        print('========================================');
        await _sessionService.refreshToken();
        return await _performCreateVideo(
          videoUrl: videoUrl,
          thumbnailUrl: thumbnailUrl,
          description: description,
          tags: tags,
          width: width,
          height: height,
          duration: duration,
        );
      }
    } catch (e) {
      print('========================================');
      print('CREATE VIDEO ERROR');
      print('========================================');
      print(e);
      rethrow;
    }
  }

  Future<bool> _performCreateVideo({
    required String videoUrl,
    required String thumbnailUrl,
    required String description,
    required List<String> tags,
    required int width,
    required int height,
    required int duration,
  }) async {
    final token = await _sessionService.getAccessToken();
    if (token == null || token.isEmpty) {
      throw Exception(
        'Token tidak ditemukan. ' 'Silakan login kembali.',
      );
    }
    final body = {
      'videoUrl': videoUrl,
      'thumbnailUrl': thumbnailUrl,
      'description': description,
      'tags': tags,
      'width': width,
      'height': height,
      'duration': duration,
    };
    final response = await http.post(
      Uri.parse(Video.videoUrl),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer ${token.trim()}',
      },
      body: jsonEncode(body),
    );
    print('========================================');
    print('CREATE VIDEO RESPONSE');
    print('Status: ${response.statusCode}');
    print('Body: ${response.body}');
    print('========================================');
    if (response.statusCode == 401) {
      throw VideoUnauthorizedException();
    }
    Map<String, dynamic>? responseData;
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        responseData = decoded;
      }
    } catch (_) {
      // Tidak semua error response harus JSON.
    }
    if (response.statusCode == 200 || response.statusCode == 201) {
      if (responseData == null) {
        return true;
      }
      if (responseData['status'] == 'success') {
        return true;
      }
      throw Exception(
        responseData['message']?.toString() ??
            responseData['messege']?.toString() ??
            'Gagal publish video.',
      );
    }
    final message = responseData?['message'] ??
        responseData?['messege'] ??
        'Gagal publish video';
    throw Exception(
      '$message (${response.statusCode})',
    );
  }
}

class VideoUnauthorizedException implements Exception {
  @override
  String toString() => 'VideoUnauthorizedException';
}