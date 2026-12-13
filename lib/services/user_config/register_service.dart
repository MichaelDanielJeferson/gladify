import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../../core/config.dart';

class RegisterService {
  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String username,
    required String mbtiType,
    required File photo,
  }) async {
    final Uri apiUrl = Uri.parse(
      UserConfig.baseUrl + UserConfig.registerEndpoint,
    );

    try {
      print('================================');
      print('REGISTER REQUEST');
      print('================================');
      print('URL: $apiUrl');
      print('Email: $email');
      print('Username: $username');
      print('MBTI Type: $mbtiType');
      print('File: ${photo.path}');
      print('File name: ${photo.path.split('/').last}');
      print('================================');

      final request = http.MultipartRequest(
        'POST',
        apiUrl,
      );

      request.fields['email'] = email;
      request.fields['password'] = password;
      request.fields['username'] = username;
      request.fields['mbti_type'] = mbtiType;

      // final multipartFile = await http.MultipartFile.fromPath(
      //   'file',
      //   profile.path,
      // );
      // request.files.add(multipartFile);

      final multipartFile = await http.MultipartFile.fromPath(
        'photo',
        photo.path,
        contentType: MediaType('image', 'jpeg'),
      );

      request.files.add(multipartFile);
      request.headers['Accept'] = 'application/json';

      print('================================');
      print('MULTIPART DATA');
      print('================================');
      print('Fields: ${request.fields}');
      print('Files: ${request.files.map((e) => e.filename).toList()}');
      print('================================');

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(
        streamedResponse,
      );

      print('================================');
      print('REGISTER RESPONSE');
      print('================================');
      print('STATUS: ${response.statusCode}');
      print('BODY: ${response.body}');
      print('================================');

      if (response.statusCode >= 200 &&
          response.statusCode < 300) {
        try {
          final decoded = jsonDecode(response.body);
          if (decoded is Map<String, dynamic>) {
            return decoded;
          }
          return {
            'success': true,
            'data': decoded,
          };
        } catch (e) {
          return {
            'success': true,
            'message': response.body,
          };
        }
      }

      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          return {
            ...decoded,
            'success': false,
            'statusCode': response.statusCode,
          };
        }
      } catch (_) {}

      return {
        'success': false,
        'statusCode': response.statusCode,
        'message': response.body,
      };
    } catch (e, stackTrace) {
      print('================================');
      print('REGISTER EXCEPTION');
      print('================================');
      print('ERROR: $e');
      print('STACK TRACE: $stackTrace');
      print('================================');

      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }
}