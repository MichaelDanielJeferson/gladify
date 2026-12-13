import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/config.dart';
import '../user_config/sessions_service.dart';

class ChangeEmailService {
  Future<Map<String, dynamic>> requestChangeEmail({
    required String oldEmail,
    required String newEmail,
  }) async {
    try {
      final sessionService = SessionService();
      await sessionService.ensureValidSession();
      final accessToken = await sessionService.getAccessToken();
      if (accessToken == null || accessToken.isEmpty) {
        return {
          'status': 'error',
          'message': 'Access token tidak ditemukan. Silakan login kembali.',
        };
      }

      final cleanOldEmail = oldEmail.trim();
      final cleanNewEmail = newEmail.trim();
      if (cleanOldEmail.isEmpty) {
        return {'status': 'error', 'message': 'Email lama wajib diisi.'};
      }
      if (cleanNewEmail.isEmpty) {
        return {'status': 'error', 'message': 'Email baru wajib diisi.'};
      }
      if (cleanOldEmail == cleanNewEmail) {
        return {
          'status': 'error',
          'message': 'Email baru tidak boleh sama dengan email lama.',
        };
      }

      final Uri apiUrl = Uri.parse(
        UserConfig.baseUrl + Verfication.requestEndpoint,
      );
      final requestBody = {
        'oldEmail': cleanOldEmail,
        'newEmail': cleanNewEmail,
      };

      print('========================================');
      print('REQUEST CHANGE EMAIL');
      print('========================================');
      print('URL: $apiUrl');
      print('Old Email: $cleanOldEmail');
      print('New Email: $cleanNewEmail');
      print('========================================');

      final response = await http.post(
        apiUrl,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
        body: jsonEncode(requestBody),
      );

      print('========================================');
      print('REQUEST CHANGE EMAIL RESPONSE');
      print('========================================');
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      print('========================================');

      Map<String, dynamic> data;
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is! Map<String, dynamic>) {
          return {
            'status': 'error',
            'message': 'Format response server tidak valid',
          };
        }
        data = decoded;
      } catch (e) {
        return {
          'status': 'error',
          'message': 'Response server tidak valid',
        };
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        // simpan email baru sementara, dipakai saat konfirmasi kode berhasil
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('pending_new_email', cleanNewEmail);
        return data;
      }

      return {
        'status': 'error',
        'message': data['message']?.toString() ??
            'Gagal mengirim permintaan ganti email',
        'data': data['data'],
      };
    } catch (e, stackTrace) {
      print('========================================');
      print('REQUEST CHANGE EMAIL ERROR');
      print('========================================');
      print('Error: $e');
      print('StackTrace: $stackTrace');
      print('========================================');
      return {
        'status': 'error',
        'message': e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> confirmChangeEmail({
    required String code,
  }) async {
    try {
      final sessionService = SessionService();
      await sessionService.ensureValidSession();
      final accessToken = await sessionService.getAccessToken();
      if (accessToken == null || accessToken.isEmpty) {
        return {
          'status': 'error',
          'message': 'Access token tidak ditemukan. Silakan login kembali.',
        };
      }

      final cleanCode = code.trim();
      if (cleanCode.length != 6) {
        return {
          'status': 'error',
          'message': 'Kode verifikasi harus 6 digit.',
        };
      }

      // ambil newEmail yang disimpan saat requestChangeEmail() sukses
      final prefs = await SharedPreferences.getInstance();
      final pendingNewEmail = prefs.getString('pending_new_email');
      if (pendingNewEmail == null || pendingNewEmail.trim().isEmpty) {
        return {
          'status': 'error',
          'message': 'Permintaan ganti email tidak ditemukan. Silakan ulangi dari awal.',
        };
      }
      final cleanNewEmail = pendingNewEmail.trim();

      final Uri apiUrl = Uri.parse(
        UserConfig.baseUrl + Verfication.confirmEndpoint,
      );

      // WAJIB: newEmail dan code
      final requestBody = {
        'newEmail': cleanNewEmail,
        'code': cleanCode,
      };

      print('========================================');
      print('CONFIRM CHANGE EMAIL');
      print('========================================');
      print('URL: $apiUrl');
      print('New Email: $cleanNewEmail');
      print('Code: $cleanCode');
      print('Request Body: ${jsonEncode(requestBody)}');
      print('========================================');

      final response = await http.post(
        apiUrl,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
        body: jsonEncode(requestBody),
      );

      print('========================================');
      print('CONFIRM CHANGE EMAIL RESPONSE');
      print('========================================');
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      print('========================================');

      Map<String, dynamic> data = {};
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          data = decoded;
        }
      } catch (e) {
        print('JSON PARSE ERROR: $e');
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        await prefs.setString('email', cleanNewEmail);
        await prefs.setString('user_email', cleanNewEmail);
        await prefs.remove('pending_new_email');
        return data;
      }

      return {
        'status': 'error',
        'message':
            data['message']?.toString() ?? 'Kode verifikasi tidak valid.',
      };
    } catch (e, stackTrace) {
      print('========================================');
      print('CONFIRM CHANGE EMAIL ERROR');
      print('========================================');
      print('Error: $e');
      print('StackTrace: $stackTrace');
      print('========================================');
      return {
        'status': 'error',
        'message': 'Terjadi kesalahan saat melakukan verifikasi.',
      };
    }
  }
}