import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/config.dart';
import '../user_config/sessions_service.dart';

class FollowService {
  final SessionService _sessionService = SessionService();
  static const Duration _requestTimeout = Duration(seconds: 15);
  static const Duration _sessionTimeout = Duration(seconds: 10);
  Future<void> follow(String targetUserId) => _send('POST', targetUserId);
  Future<void> unfollow(String targetUserId) => _send('DELETE', targetUserId);

  Future<void> _send(String method, String targetUserId) async {
    final id = targetUserId.trim();
    if (id.isEmpty) throw Exception('Target user ID tidak valid.');
    try {
      await _sessionService.ensureValidSession().timeout(_sessionTimeout);
    } on TimeoutException {
      throw Exception('Koneksi bermasalah. Coba lagi.');
    }
    var token = await _sessionService.getAccessToken();
    if (token == null) {
      throw Exception('Access token tidak ditemukan. Silakan login kembali.');
    }
    var response = await _request(method, id, token);
    if (response.statusCode == 401) {
      try {
        await _sessionService.refreshToken().timeout(_sessionTimeout);
      } on TimeoutException {
        throw Exception('Koneksi bermasalah. Coba lagi.');
      }
      token = await _sessionService.getAccessToken();
      if (token == null) {
        throw Exception('Access token baru tidak ditemukan.');
      }
      response = await _request(method, id, token);
    }
    if (method == 'POST' && response.statusCode == 409) return;
    if (method == 'DELETE' && response.statusCode == 404) return;
    if (response.statusCode < 200 || response.statusCode >= 300) {
      String message = method == 'DELETE'
          ? 'Gagal memproses unfollow (${response.statusCode}).'
          : 'Gagal memproses follow (${response.statusCode}).';
      try {
        final body = jsonDecode(response.body);
        if (body is Map<String, dynamic>) {
          message = body['message']?.toString() ?? message;
        }
      } catch (_) {}
      throw Exception(message);
    }
    if (response.statusCode == 204 || response.body.trim().isEmpty) return;
    dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      if (method == 'DELETE') return;
      throw Exception('Response server tidak valid.');
    }
    if (decoded is! Map<String, dynamic> || decoded['status'] != 'success') {
      throw Exception(
        (decoded is Map ? decoded['message']?.toString() : null) ??
            (method == 'DELETE'
                ? 'Gagal memproses unfollow.'
                : 'Gagal memproses follow.'),
      );
    }
  }

  Future<http.Response> _request(String method, String id, String token) async {
    final path = Follow.follByIdEndpoint.replaceFirst('{targetUserId}', id);
    final uri = Uri.parse('${Follow.followUrl}$path');
    final headers = {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
    try {
      if (method == 'DELETE') {
        return await http.delete(uri, headers: headers).timeout(_requestTimeout);
      }
      return await http.post(uri, headers: headers).timeout(_requestTimeout);
    } catch (_) {
      throw Exception('Koneksi bermasalah. Coba lagi.');
    }
  }
}