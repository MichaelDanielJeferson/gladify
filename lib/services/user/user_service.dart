import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/config.dart';
import '../user_config/sessions_service.dart';

class UserService {
  static const String userIdKey = 'user_id';
  final SessionService _sessionService = SessionService();

  Future<Map<String, dynamic>> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString(userIdKey);
    if (userId == null || userId.trim().isEmpty) {
      throw Exception('User ID tidak ditemukan.');
    }
    final accessToken = await _sessionService.getAccessToken();
    if (accessToken == null || accessToken.trim().isEmpty) {
      throw Exception('Access token tidak ditemukan. ' 'Silakan login kembali.',
      );
    }
    final url = '${User.userUrl}${User.userIdEndpoint.replaceAll('{id}', userId.trim())}';
    print('========================================');
    print('GET CURRENT USER');
    print('========================================');
    print('User ID: ${userId.trim()}');
    print('Access Token tersedia: true');
    print('URL: $url');
    print('========================================');
    final response = await http.get(
      Uri.parse(url),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer ${accessToken.trim()}',
      },
    );
    print('========================================');
    print('USER RESPONSE');
    print('========================================');
    print('Status: ${response.statusCode}');
    print('Body: ${response.body}');
    print('========================================');
    if (response.statusCode == 401) {
      print('========================================');
      print('USER REQUEST: 401');
      print('========================================');
      throw Exception(
        'Access token tidak valid saat mengambil data user.',
      );
    }
    if (response.statusCode != 200) {
      String message = 'Gagal mendapatkan data user ' '(${response.statusCode}).';
      try {
        final errorBody = jsonDecode(response.body);
        if (errorBody is Map<String, dynamic>) {
          message = errorBody['message']?.toString() ?? message;
        }
      } catch (_) {
        // Abaikan jika response bukan JSON
      }
      throw Exception(message);
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw Exception('Response user tidak valid.');
    }
    if (decoded['status'] != 'success') {
      throw Exception(
        decoded['message']?.toString() ?? 'Gagal mendapatkan data user.'
      );
    }
    final data = decoded['data'];
    if (data is! Map<String, dynamic>) {
      throw Exception('Data user tidak valid.');
    }
    return data;
  }

  Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString(userIdKey);
    if (userId == null || userId.trim().isEmpty) {
      return null;
    }
    return userId.trim();
  }

  Future<void> saveUserId(
    String userId,
  ) async {
    final trimmedUserId = userId.trim();
    if (trimmedUserId.isEmpty) {
      throw Exception('User ID tidak boleh kosong.');
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(userIdKey, trimmedUserId);
    print('========================================');
    print('USER ID DISIMPAN');
    print('========================================');
    print('User ID: $trimmedUserId');
    print('========================================');
  }

  Future<void> clearUserId() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(userIdKey);
    print('User ID lokal dihapus.');
  }
}

class EditUserService {
  static const String userIdKey = 'user_id';

  final SessionService _sessionService = SessionService();

  Future<Map<String, dynamic>> updateUser({
    required String bio,
    required List<String> links,
  }) async {
    // Ambil User ID dari local storage
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString(userIdKey);

    if (userId == null || userId.trim().isEmpty) {
      throw Exception('User ID tidak ditemukan.');
    }

    // Ambil access token terbaru
    final accessToken = await _sessionService.getAccessToken();

    if (accessToken == null || accessToken.trim().isEmpty) {
      throw Exception(
        'Access token tidak ditemukan. Silakan login kembali.',
      );
    }

    final url = '${User.userUrl}${User.userIdEndpoint.replaceAll('{id}', userId.trim())}';

    final body = {
      'bio': bio.trim(),
      'links': links,
    };

    print('========================================');
    print('UPDATE USER');
    print('========================================');
    print('User ID: ${userId.trim()}');
    print('URL: $url');
    print('Request Body: ${jsonEncode(body)}');
    print('========================================');

    final response = await http.put(
      Uri.parse(url),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${accessToken.trim()}',
      },
      body: jsonEncode(body),
    );

    print('========================================');
    print('UPDATE USER RESPONSE');
    print('========================================');
    print('Status: ${response.statusCode}');
    print('Body: ${response.body}');
    print('========================================');

    if (response.statusCode == 401) {
      throw Exception(
        'Access token tidak valid saat mengubah data user.',
      );
    }

    if (response.statusCode < 200 ||
        response.statusCode >= 300) {
      String message =
          'Gagal mengubah data user (${response.statusCode}).';

      try {
        final errorBody = jsonDecode(response.body);

        if (errorBody is Map<String, dynamic>) {
          message =
              errorBody['message']?.toString() ?? message;
        }
      } catch (_) {
        // Response bukan JSON
      }

      throw Exception(message);
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw Exception(
        'Response edit user tidak valid.',
      );
    }

    if (decoded['status'] != 'success') {
      throw Exception(
        decoded['message']?.toString() ??
            'Gagal mengubah data user.',
      );
    }

    final data = decoded['data'];

    if (data is! Map<String, dynamic>) {
      throw Exception(
        'Data user hasil update tidak valid.',
      );
    }

    return data;
  }

  Future<Map<String, dynamic>> updateAccount({
    required String username,
    String? photoUrl,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString(userIdKey);
    if (userId == null || userId.trim().isEmpty) {
      throw Exception('User ID tidak ditemukan.');
    }
    final accessToken = await _sessionService.getAccessToken();
    if (accessToken == null || accessToken.trim().isEmpty) {
      throw Exception(
        'Access token tidak ditemukan. Silakan login kembali.',
      );
    }
    final url = '${User.userUrl}${User.userIdEndpoint.replaceAll('{id}', userId.trim())}';
    final body = <String, dynamic>{
      'username': username.trim(),
      'photo_url': photoUrl,
    };
    print('========================================');
    print('UPDATE ACCOUNT');
    print('========================================');
    print('User ID: ${userId.trim()}');
    print('URL: $url');
    print('Request Body: ${jsonEncode(body)}');
    print('========================================');
    final response = await http.put(
      Uri.parse(url),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${accessToken.trim()}',
      },
      body: jsonEncode(body),
    );
    print('========================================');
    print('UPDATE ACCOUNT RESPONSE');
    print('========================================');
    print('Status: ${response.statusCode}');
    print('Body: ${response.body}');
    print('========================================');
    if (response.statusCode == 401) {
      throw Exception(
        'Access token tidak valid saat mengubah account.',
      );
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      String message = 'Gagal mengubah account (${response.statusCode}).';
      try {
        final errorBody = jsonDecode(response.body);
        if (errorBody is Map<String, dynamic>) {
          message = errorBody['message']?.toString() ?? message;
        }
      } catch (_) {
        // Response bukan JSON
      }
      throw Exception(message);
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw Exception(
        'Response update account tidak valid.',
      );
    }
    if (decoded['status'] != 'success') {
      throw Exception(
        decoded['message']?.toString() ?? 'Gagal mengubah account.',
      );
    }
    final data = decoded['data'];
    if (data is! Map<String, dynamic>) {
      throw Exception(
        'Data account hasil update tidak valid.',
      );
    }
    return data;
  }
}