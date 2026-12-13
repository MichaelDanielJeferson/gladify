// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'package:shared_preferences/shared_preferences.dart';
// import '../../core/config.dart';

// class LoginService {
//   static const String tokenKey = 'token';
//   static const String refreshTokenKey = 'refreshToken';

//   Future<Map<String, dynamic>> login({
//     required String email,
//     required String password,
//   }) async {
//     try {
//       final response = await http.post(
//         Uri.parse(
//           '${UserConfig.baseUrl}${UserConfig.loginEndpoint}',
//         ),
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//         },
//         body: jsonEncode({
//           'email': email,
//           'password': password,
//         }),
//       );

//       print('LOGIN STATUS: ${response.statusCode}');
//       print('LOGIN BODY: ${response.body}');

//       final result =
//           jsonDecode(response.body) as Map<String, dynamic>;

//       return result;
//     } catch (e) {
//       print('LOGIN ERROR: $e');

//       return {
//         'status': 'error',
//         'message': 'Terjadi kesalahan saat login',
//         'error': e.toString(),
//       };
//     }
//   }

//   Future<void> saveTokens({
//     required String accessToken,
//     required String refreshToken,
//   }) async {
//     final prefs = await SharedPreferences.getInstance();

//     await prefs.setString(
//       tokenKey,
//       accessToken.trim(),
//     );

//     await prefs.setString(
//       refreshTokenKey,
//       refreshToken.trim(),
//     );
//   }

//   Future<String?> getToken() async {
//     final prefs = await SharedPreferences.getInstance();
//     return prefs.getString(tokenKey);
//   }

//   Future<String?> getRefreshToken() async {
//     final prefs = await SharedPreferences.getInstance();
//     return prefs.getString(refreshTokenKey);
//   }

//   Future<bool> isLoggedIn() async {
//     final token = await getToken();

//     return token != null && token.isNotEmpty;
//   }
// }

// class LogoutService {
//   Future<Map<String, dynamic>> logout() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       final token = prefs.getString('token');
//       if (token == null || token.isEmpty) {
//         return {
//           'status': 'error',
//           'message': 'Token tidak ditemukan',
//         };
//       }
//       final response = await http.post(
//         Uri.parse(
//           '${UserConfig.baseUrl}${UserConfig.logoutEndpoint}',
//         ),
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//         },
//         body: jsonEncode({
//           'token': token,
//         }),
//       );
//       print('LOGOUT STATUS: ${response.statusCode}');
//       final Map<String, dynamic> result = jsonDecode(response.body) as Map<String, dynamic>;
//       if (response.statusCode >= 200 && response.statusCode < 300) {
//         await prefs.remove('token');
//         await prefs.remove('refresh_token');
//         await prefs.remove('user_id');
//       }
//       return result;
//     } catch (e) {
//       print('LOGOUT ERROR: $e');
//       return {
//         'status': 'error',
//         'message': 'Terjadi kesalahan saat logout',
//         'error': e.toString(),
//       };
//     }
//   }
// }







import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/config.dart';

class LoginService {
  static const String tokenKey = 'token';
  static const String refreshTokenKey = 'refreshToken';

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(
          '${UserConfig.baseUrl}${UserConfig.loginEndpoint}',
        ),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      print('LOGIN STATUS: ${response.statusCode}');
      print('LOGIN BODY: ${response.body}');

      final result =
          jsonDecode(response.body) as Map<String, dynamic>;

      return result;
    } catch (e) {
      print('LOGIN ERROR: $e');

      return {
        'status': 'error',
        'message': 'Terjadi kesalahan saat login',
        'error': e.toString(),
      };
    }
  }

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      tokenKey,
      accessToken.trim(),
    );

    await prefs.setString(
      refreshTokenKey,
      refreshToken.trim(),
    );
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(tokenKey);
  }

  Future<String?> getRefreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(refreshTokenKey);
  }

  Future<bool> isLoggedIn() async {
    final token = await getToken();

    return token != null && token.isNotEmpty;
  }
}

class LogoutService {
  static const String languageKey = 'language';

  /// Hapus data login + reset bahasa ke device default.
  Future<void> _clearLocalSession(SharedPreferences prefs) async {
    await prefs.remove('token');
    await prefs.remove('refresh_token');
    await prefs.remove('user_id');
    await prefs.remove(languageKey);
  }

  Future<Map<String, dynamic>> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null || token.isEmpty) {
        await _clearLocalSession(prefs);
        return {
          'status': 'error',
          'message': 'Token tidak ditemukan',
        };
      }

      final response = await http.post(
        Uri.parse(
          '${UserConfig.baseUrl}${UserConfig.logoutEndpoint}',
        ),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'token': token,
        }),
      );

      print('LOGOUT STATUS: ${response.statusCode}');
      print('LOGOUT BODY: ${response.body}');

      final Map<String, dynamic> result =
          jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode >= 200 && response.statusCode < 300) {
        await _clearLocalSession(prefs);
        return result;
      }

      return result;
    } catch (e) {
      print('LOGOUT ERROR: $e');
      return {
        'status': 'error',
        'message': 'Terjadi kesalahan saat logout',
        'error': e.toString(),
      };
    }
  }
}