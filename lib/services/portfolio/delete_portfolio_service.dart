import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import '../../core/config.dart';
import '../user_config/sessions_service.dart';

class DeletePortfolioService {
  final Dio _dio;
  final SessionService _sessionService;

  DeletePortfolioService({Dio? dio, SessionService? sessionService})
      : _dio = dio ??
            Dio(BaseOptions(
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 15),
              headers: {
                'Accept': 'application/json',
                'Content-Type': 'application/json',
              },
            )),
        _sessionService = sessionService ?? SessionService();

  /// Menghapus portfolio berdasarkan [portfolioId].
  /// Melempar Exception jika gagal, dan mengembalikan `true` jika berhasil.
  Future<bool> deletePortfolio(String portfolioId) async {
    final cleanId = portfolioId.trim();
    if (cleanId.isEmpty) {
      throw Exception('Portfolio ID tidak valid.');
    }

    // 1. Pastikan session/token masih valid (refresh otomatis jika expired).
    try {
      await _sessionService.ensureValidSession();
    } catch (e) {
      throw Exception('Sesi tidak valid. Silakan login kembali. ($e)');
    }

    // 2. Ambil access token terbaru (bisa saja baru di-refresh).
    final accessToken = await _sessionService.getAccessToken();
    if (accessToken == null || accessToken.trim().isEmpty) {
      throw Exception('Access token tidak ditemukan. Silakan login kembali.');
    }

    // 3. Bangun URL DELETE.
    final url =
        '${Portfolios.portfolioUrl}${Portfolios.delPortEndpoint.replaceAll('{portfoliosId}', cleanId)}';

    if (kDebugMode) {
      print('DELETE PORTFOLIO: $url');
    }

    // 4. Kirim request DELETE.
    late Response response;
    try {
      response = await _dio.delete(
        url,
        options: Options(
          headers: {
            'Authorization': 'Bearer ${accessToken.trim()}',
          },
        ),
      );
    } on DioException catch (e) {
      final status = e.response?.statusCode;

      // Jika 401/403, coba refresh sekali lagi lalu ulangi request.
      if (status == 401 || status == 403) {
        try {
          await _sessionService.refreshToken();
        } catch (_) {
          await _sessionService.clearSession();
          throw Exception('Sesi berakhir. Silakan login kembali.');
        }
        final newToken = await _sessionService.getAccessToken();
        if (newToken == null || newToken.trim().isEmpty) {
          await _sessionService.clearSession();
          throw Exception('Sesi berakhir. Silakan login kembali.');
        }
        try {
          response = await _dio.delete(
            url,
            options: Options(
              headers: {
                'Authorization': 'Bearer ${newToken.trim()}',
              },
            ),
          );
        } on DioException catch (e2) {
          throw Exception(
            'Gagal menghapus portfolio (${e2.response?.statusCode ?? 'network'}).',
          );
        }
      } else {
        throw Exception(
          'Gagal menghapus portfolio (${status ?? 'network'}).',
        );
      }
    }

    // 5. Validasi response.
    final statusCode = response.statusCode ?? 0;
    if (statusCode != 200 && statusCode != 201 && statusCode != 204) {
      throw Exception('Gagal menghapus portfolio ($statusCode).');
    }

    // 204 No Content = sukses tanpa body.
    if (statusCode == 204) return true;

    final body = response.data;
    Map<String, dynamic>? decoded;
    if (body is Map<String, dynamic>) {
      decoded = body;
    } else if (body is String && body.trim().isNotEmpty) {
      try {
        final parsed = jsonDecode(body);
        if (parsed is Map<String, dynamic>) decoded = parsed;
      } catch (_) {
        // biarkan null
      }
    }

    if (decoded == null) {
      // Response tidak bisa diparse tapi status 2xx -> anggap sukses.
      return true;
    }
    if (decoded['status'] == 'success') return true;

    throw Exception(
      decoded['message']?.toString() ?? 'Gagal menghapus portfolio.',
    );
  }
}