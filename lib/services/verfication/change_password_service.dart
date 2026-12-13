import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/config.dart';
import '../user_config/sessions_service.dart';

class ChangePasswordService {
  final SessionService _sessionService = SessionService();

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    print('========================================');
    print('CHANGE PASSWORD');
    print('========================================');

    // 1. Pastikan token masih berlaku. Kalau expired, SessionService
    //    otomatis refresh & menyimpan token baru ke local storage.
    await _sessionService.ensureValidSession();

    final accessToken = await _sessionService.getAccessToken();
    if (accessToken == null || accessToken.trim().isEmpty) {
      throw Exception(
        'Access token tidak ditemukan. Silakan login kembali.',
      );
    }

    // 2. Panggil endpoint change password pakai token yang sudah valid.
    final url = '${Verfication.verifyUrl}${Verfication.changpasEndpoint}';
    late http.Response response;
    try {
      response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
        body: jsonEncode({
          'currentPassword': currentPassword.trim(),
          'newPassword': newPassword.trim(),
        }),
      );
    } catch (e) {
      throw Exception(
        'Tidak dapat terhubung ke server saat mengganti password.',
      );
    }

    print('Change password status: ${response.statusCode}');
    print('Change password response: ${response.body}');

    if (response.statusCode == 401) {
      throw Exception(
        'Sesi sudah tidak valid. Silakan login kembali.',
      );
    }
    if (response.statusCode == 403) {
      throw Exception(
        'Akses ditolak oleh server (403).',
      );
    }
    if (response.statusCode != 200 && response.statusCode != 201) {
      final decoded = _tryDecode(response.body);
      throw Exception(
        decoded?['message']?.toString() ??
            'Gagal mengganti password (${response.statusCode}).',
      );
    }

    final decoded = _decodeResponse(response.body);
    if (decoded['status'] != 'success') {
      throw Exception(
        decoded['message']?.toString() ?? 'Gagal mengganti password.',
      );
    }

    print('========================================');
    print('PASSWORD BERHASIL DIGANTI');
    print('========================================');
  }

  Map<String, dynamic> _decodeResponse(String body) {
    try {
      final json = jsonDecode(body);
      if (json is! Map<String, dynamic>) {
        throw Exception();
      }
      return json;
    } catch (_) {
      throw Exception('Response server tidak valid.');
    }
  }

  Map<String, dynamic>? _tryDecode(String body) {
    try {
      final json = jsonDecode(body);
      if (json is Map<String, dynamic>) return json;
      return null;
    } catch (_) {
      return null;
    }
  }
}


class ResetPasswordService {
  Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String deviceId,
    required String newPassword,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(
          '${Verfication.verifyUrl}${Verfication.resetpassEndpoint}',
        ),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'deviceId': deviceId,
          'newPassword': newPassword,
        }),
      );

      print('========================================');
      print('RESET PASSWORD');
      print('========================================');
      print('STATUS: ${response.statusCode}');
      print('BODY: ${response.body}');
      print('========================================');

      final result =
          jsonDecode(response.body) as Map<String, dynamic>;

      return result;
    } catch (e) {
      print('RESET PASSWORD ERROR: $e');

      return {
        'status': 'error',
        'message': 'Terjadi kesalahan saat reset password',
        'error': e.toString(),
      };
    }
  }
}