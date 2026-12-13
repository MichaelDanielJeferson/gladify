import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';
import '../../core/config.dart';
import '../user_config/sessions_service.dart';

class UploadService {
  final SessionService _sessionService = SessionService();

  Future<String> uploadFile({
    required File file,
    required String category,
    void Function(double progress)? onProgress,
  }) async {
    try {
      print('========================================');
      print('UPLOAD FILE');
      print('========================================');
      print('File: ${file.path}');
      print('Category: $category');
      if (!await file.exists()) {
        throw Exception('File tidak ditemukan: ${file.path}');
      }
      final normalizedCategory = category.trim().toUpperCase();
      const allowedCategories = {
        'PHOTO',
        'VIDEO',
        'VOICE',
        'DOCUMENT',
      };
      if (!allowedCategories.contains(normalizedCategory)) {
        throw Exception('Category upload tidak valid: $normalizedCategory');
      }
      final fileSize = await file.length();
      final fileSizeInMb = fileSize / (1024 * 1024);
      print('File size: ${fileSizeInMb.toStringAsFixed(2)} MB');
      _validateFileSize(
        category: normalizedCategory,
        sizeInMb: fileSizeInMb,
      );
      await _sessionService.ensureValidSession();
      try {
        return await _performUpload(
          file: file,
          category: normalizedCategory,
          onProgress: onProgress,
        );
      } on UploadUnauthorizedException {
        print('========================================');
        print('UPLOAD MENDAPAT 401');
        print('REFRESH TOKEN DAN RETRY UPLOAD');
        print('========================================');
        await _sessionService.refreshToken();
        return await _performUpload(
          file: file,
          category: normalizedCategory,
          onProgress: onProgress,
        );
      }
    } catch (e) {
      print('========================================');
      print('UPLOAD ERROR');
      print('Exception: $e');
      print('========================================');
      rethrow;
    }
  }

  Future<String> _performUpload({
    required File file,
    required String category,
    void Function(double progress)? onProgress,
  }) async {
    final token = await _sessionService.getAccessToken();
    if (token == null || token.isEmpty) {
      throw Exception('Token tidak ditemukan. Silakan login kembali.');
    }
    final uri = Uri.parse(Upload.uploadUrl).replace(
      queryParameters: {'category': category},
    );
    print('Upload URL: $uri');
    final fileName = file.uri.pathSegments.isNotEmpty
        ? file.uri.pathSegments.last
        : 'file';
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(minutes: 5),
        receiveTimeout: const Duration(minutes: 5),
        validateStatus: (status) => status != null && status < 500,
        headers: {
          'Authorization': 'Bearer ${token.trim()}',
          'Accept': 'application/json',
        },
      ),
    );
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        file.path,
        filename: fileName,
        contentType: _getContentType(file: file, category: category),
      ),
    });
    late Response<dynamic> response;
    try {
      response = await dio.post(
        uri.toString(),
        data: formData,
        onSendProgress: (sent, total) {
          if (total > 0) {
            final progress = (sent / total).clamp(0.0, 1.0);
            onProgress?.call(progress);
          }
        },
      );
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == 401) {
        throw UploadUnauthorizedException();
      }
      throw Exception(
        'Upload gagal: ${e.message ?? e.type.name}',
      );
    }
    print('========================================');
    print('UPLOAD RESPONSE');
    print('Status: ${response.statusCode}');
    print('Body: ${response.data}');
    print('========================================');
    if (response.statusCode == 401) {
      throw UploadUnauthorizedException();
    }
    Map<String, dynamic>? responseData;
    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      responseData = raw;
    } else if (raw is String) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) responseData = decoded;
      } catch (_) {
        throw Exception('Response upload bukan JSON yang valid.');
      }
    } else {
      throw Exception('Response upload bukan JSON yang valid.');
    }
    if (response.statusCode == 200 || response.statusCode == 201) {
      if (responseData?['status'] == 'success') {
        final data = responseData?['data'];
        if (data is Map<String, dynamic>) {
          final url = data['url'];
          if (url is String && url.trim().isNotEmpty) {
            print('========================================');
            print('UPLOAD BERHASIL');
            print('Uploaded URL: ${url.trim()}');
            print('========================================');
            return url.trim();
          }
        }
      }
      throw Exception('Upload berhasil tetapi data.url tidak ditemukan.');
    }
    final message = responseData?['message'] ?? responseData?['messege'] ?? 'Upload gagal';
    throw Exception('$message (${response.statusCode})');
  }

  void _validateFileSize({
    required String category,
    required double sizeInMb,
  }) {
    double maxSize;
    switch (category) {
      case 'PHOTO':
        maxSize = 10;
        break;
      case 'VOICE':
        maxSize = 20;
        break;
      case 'DOCUMENT':
        maxSize = 20;
        break;
      case 'VIDEO':
        maxSize = 200;
        break;
      default:
        throw Exception('Category tidak valid.');
    }
    if (sizeInMb > maxSize) {
      throw Exception('Ukuran $category maksimal $maxSize MB.');
    }
  }

  MediaType _getContentType({
    required File file,
    required String category,
  }) {
    final extension = file.path.split('.').last.toLowerCase();
    if (extension == 'webm') {
      if (category == 'VOICE') {
        return MediaType('audio', 'webm');
      }
      return MediaType('video', 'webm');
    }
    switch (extension) {
      case 'jpg':
      case 'jpeg':
        return MediaType('image', 'jpeg');
      case 'png':
        return MediaType('image', 'png');
      case 'webp':
        return MediaType('image', 'webp');
      case 'heic':
        return MediaType('image', 'heic');
      case 'heif':
        return MediaType('image', 'heif');
      case 'mp4':
        return MediaType('video', 'mp4');
      case 'mov':
      case 'qt':
        return MediaType('video', 'quicktime');
      case 'mp3':
        return MediaType('audio', 'mpeg');
      case 'ogg':
        return MediaType('audio', 'ogg');
      case 'wav':
        return MediaType('audio', 'wav');
      case 'pdf':
        return MediaType('application', 'pdf');
      default:
        return MediaType('application', 'octet-stream');
    }
  }
}

class UploadUnauthorizedException implements Exception {
  @override
  String toString() => 'UploadUnauthorizedException';
}