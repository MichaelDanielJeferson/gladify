import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/config.dart';
import '../id/device_id_service.dart';

class VerifyService {
  Future<Map<String, dynamic>> verifyEmail({
    required String email,
    required String code,
  }) async {
    final Uri apiUrl = Uri.parse(
      Verfication.verifyUrl + Verfication.verifyEndpoint,
    );
    try {
      print('================================');
      print('VERIFY EMAIL');
      print('================================');
      print('URL: $apiUrl');
      print('Email: $email');
      print('Code: $code');
      print('================================');
      final response = await http.post(
        apiUrl,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'code': code,
        }),
      );
      print('Verify status: ${response.statusCode}');
      print('Verify response: ${response.body}');
      Map<String, dynamic> data;
      try {
        data = jsonDecode(response.body) as Map<String, dynamic>;
      } catch (e) {
        return {
          'status': 'error',
          'message': 'Response server tidak valid',
        };
      }
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return data;
      }
      return {
        'status': 'error',
        'message': data['message']?.toString() ?? 'Verifikasi email gagal',
        'data': data['data'],
      };
    } catch (e, stackTrace) {
      print('================================');
      print('VERIFY EMAIL ERROR');
      print('================================');
      print('Error: $e');
      print('StackTrace: $stackTrace');
      print('================================');
      return {
        'status': 'error',
        'message': e.toString(),
      };
    }
  }
}

class ResendCode {
  static const String resendUrl = '${Verfication.verifyUrl}${Verfication.resendcodeEndpoint}';

  Future<Map<String, dynamic>> resendVerificationCode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final email = prefs.getString('email');
      if (email == null || email.trim().isEmpty) {
        return {
          'status': 'error',
          'message': 'Email tidak ditemukan.',
        };
      }
      final Uri apiUrl = Uri.parse(resendUrl);
      print('================================');
      print('RESEND VERIFICATION CODE');
      print('================================');
      print('URL: $apiUrl');
      print('Email: $email');
      print('================================');
      final response = await http.post(
        apiUrl,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': email.trim(),
        }),
      );
      print('Resend status: ${response.statusCode}');
      print('Resend response: ${response.body}');
      Map<String, dynamic> data;
      try {
        data = jsonDecode(response.body) as Map<String, dynamic>;
      } catch (e) {
        return {
          'status': 'error',
          'message': 'Response server tidak valid',
        };
      }
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return data;
      }
      return {
        'status': 'error',
        'message': data['message']?.toString() ?? 'Gagal mengirim ulang kode verifikasi',
        'data': data['data'],
      };
    } catch (e, stackTrace) {
      print('================================');
      print('RESEND VERIFICATION CODE ERROR');
      print('================================');
      print('Error: $e');
      print('StackTrace: $stackTrace');
      print('================================');
      return {
        'status': 'error',
        'message': e.toString(),
      };
    }
  }
}

class ForgetPassword {
  static const String forgetPasswordUrl = '${Verfication.verifyUrl}${Verfication.forgetpassEndpoint}';
  Future<Map<String, dynamic>> requestForgetPassword() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final email = prefs.getString('email');
      if (email == null || email.trim().isEmpty) {
        return {
          'status': 'error',
          'message': 'Email tidak ditemukan.',
        };
      }
      final cleanEmail = email.trim();
      final deviceIdService = DeviceIdService();
      final deviceId = await deviceIdService.getDeviceId();
      if (deviceId.trim().isEmpty) {
        return {
          'status': 'error',
          'message': 'Device ID tidak ditemukan.',
        };
      }
      final cleanDeviceId = deviceId.trim();
      if (cleanDeviceId.length > 255) {
        return {
          'status': 'error',
          'message': 'Device ID maksimal 255 karakter.',
        };
      }
      final Uri apiUrl = Uri.parse(forgetPasswordUrl);
      final Map<String, dynamic> requestBody = {'email': cleanEmail, 'deviceId': cleanDeviceId};
      print('========================================');
      print('FORGET PASSWORD');
      print('========================================');
      print('METHOD: POST');
      print('URL: $apiUrl');
      print('Email: $cleanEmail');
      print('Device ID: $cleanDeviceId');
      print('Device ID Length: ${cleanDeviceId.length}');
      print('Request Body: ${jsonEncode(requestBody)}');
      print('========================================');
      final response = await http.post(
        apiUrl,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(requestBody),
      );
      print('========================================');
      print('FORGET PASSWORD RESPONSE');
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
        print('========================================');
        print('FORGET PASSWORD SUCCESS');
        print('========================================');
        print('Status: ${data['status']}');
        print('Message: ${data['message']}');
        print('Dev OTP: ${data['dev_otp']}');
        print('========================================');
        return data;
      }
      return {
        'status': 'error',
        'message': data['message']?.toString() ??
            'Gagal meminta kode verifikasi',
        'data': data['data'],
      };
    } catch (e, stackTrace) {
      print('========================================');
      print('FORGET PASSWORD ERROR');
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
}

class VerifyForgetPassword {
  verifyResetPassword({
    required String code,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final email = prefs.getString('email');
      if (email == null || email.trim().isEmpty) {
        return {
          'status': 'error',
          'message': 'Email tidak ditemukan.',
        };
      }
      final cleanEmail = email.trim();
      final deviceId = prefs.getString('deviceId');
      if (deviceId == null || deviceId.trim().isEmpty) {
        return {
          'status': 'error',
          'message': 'Device ID tidak ditemukan.',
        };
      }
      final cleanDeviceId = deviceId.trim();
      final cleanCode = code.trim();
      if (cleanCode.length != 6) {
        return {
          'status': 'error',
          'message': 'Kode verifikasi harus 6 digit.',
        };
      }
      final url = Uri.parse(
        '${Verfication.verifyUrl}${Verfication.verifypassEndpoint}',
      );
      print('================================');
      print('VERIFY FORGOT PASSWORD');
      print('================================');
      print('Email: $cleanEmail');
      print('Device ID: $cleanDeviceId');
      print('Code: $cleanCode');
      print('================================');
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': cleanEmail,
          'deviceId': cleanDeviceId,
          'code': cleanCode,
        }),
      );
      print('================================');
      print('VERIFY FORGOT PASSWORD RESPONSE');
      print('================================');
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      print('================================');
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
        return data;
      }
      return {
        'status': 'error',
        'message': data['message']?.toString() ?? 'Kode verifikasi tidak valid.',
      };
    } catch (e, stackTrace) {
      print('================================');
      print('VERIFY FORGOT PASSWORD ERROR');
      print('================================');
      print('Error: $e');
      print('StackTrace: $stackTrace');
      print('================================');
      return {
        'status': 'error',
        'message': 'Terjadi kesalahan saat melakukan verifikasi.',
      };
    }
  }
}