// lib/services/portfolio/post_portfolio_service.dart
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import '../../core/config.dart';
import '../user_config/sessions_service.dart';
import 'get_portfolio_service.dart';

class PortfolioUnauthorizedException implements Exception {
  @override
  String toString() => 'PortfolioUnauthorizedException';
}

class PostPortfolioService {
  final SessionService _sessionService = SessionService();

  Future<PortfolioItem> createPortfolio({
    required String fileUrl,
    required String jobTitle,
    required String description,
    String? thumbnailPortfolio,
  }) async {
    final cleanUrl = fileUrl.trim();
    final cleanTitle = jobTitle.trim();
    final cleanDesc = description.trim();
    final cleanThumb = (thumbnailPortfolio ?? '').trim();

    if (cleanUrl.isEmpty) {
      throw Exception('File URL tidak boleh kosong.');
    }
    if (cleanUrl.length > 255) {
      throw Exception('File URL maksimal 255 karakter.');
    }
    if (cleanTitle.isEmpty) {
      throw Exception('Job title tidak boleh kosong.');
    }
    if (cleanTitle.length > 100) {
      throw Exception('Job title maksimal 100 karakter.');
    }
    if (cleanDesc.isEmpty) {
      throw Exception('Deskripsi tidak boleh kosong.');
    }
    if (cleanDesc.length > 500) {
      throw Exception('Deskripsi maksimal 500 karakter.');
    }
    if (cleanThumb.isNotEmpty && cleanThumb.length > 255) {
      throw Exception('Thumbnail URL maksimal 255 karakter.');
    }

    await _sessionService.ensureValidSession();

    try {
      return await _performCreate(
        fileUrl: cleanUrl,
        jobTitle: cleanTitle,
        description: cleanDesc,
        thumbnailPortfolio: cleanThumb.isEmpty ? null : cleanThumb,
      );
    } on PortfolioUnauthorizedException {
      if (kDebugMode) {
        print('CREATE PORTFOLIO 401 -> REFRESH TOKEN & RETRY');
      }
      await _sessionService.refreshToken();
      return await _performCreate(
        fileUrl: cleanUrl,
        jobTitle: cleanTitle,
        description: cleanDesc,
        thumbnailPortfolio: cleanThumb.isEmpty ? null : cleanThumb,
      );
    }
  }

  Future<PortfolioItem> _performCreate({
    required String fileUrl,
    required String jobTitle,
    required String description,
    String? thumbnailPortfolio,
  }) async {
    final token = await _sessionService.getAccessToken();
    if (token == null || token.isEmpty) {
      throw Exception('Token tidak ditemukan. Silakan login kembali.');
    }

    final uri = Uri.parse(
      '${Portfolios.portfolioUrl}${Portfolios.postPortEndpoint}',
    );
    if (kDebugMode) print('CREATE PORTFOLIO: $uri');

    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 20),
        validateStatus: (status) => status != null && status < 500,
        headers: {
          'Authorization': 'Bearer ${token.trim()}',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    final body = <String, dynamic>{
      'fileUrl': fileUrl,
      'jobTitle': jobTitle,
      'description': description,
    };
    if (thumbnailPortfolio != null && thumbnailPortfolio.isNotEmpty) {
      body['thumbnailPortfolio'] = thumbnailPortfolio;
    }

    late Response<dynamic> response;
    try {
      response = await dio.post(uri.toString(), data: jsonEncode(body));
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == 401) {
        throw PortfolioUnauthorizedException();
      }
      throw Exception('Gagal membuat portofolio: ${e.message ?? e.type.name}');
    }

    if (kDebugMode) {
      print('CREATE PORTFOLIO STATUS: ${response.statusCode}');
      print('CREATE PORTFOLIO BODY  : ${response.data}');
    }

    if (response.statusCode == 401) {
      throw PortfolioUnauthorizedException();
    }

    Map<String, dynamic>? decoded;
    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      decoded = raw;
    } else if (raw is String) {
      try {
        final json = jsonDecode(raw);
        if (json is Map<String, dynamic>) decoded = json;
      } catch (_) {
        throw Exception('Response server tidak valid.');
      }
    } else {
      throw Exception('Response server tidak valid.');
    }

    if (response.statusCode == 200 || response.statusCode == 201) {
      if (decoded?['status'] == 'success') {
        final data = decoded?['data'];
        if (data is Map<String, dynamic>) {
          final parsed = PortfolioItem.fromJson(data);
          // Backend kadang tidak mengembalikan field lengkap -> isi dari
          // request supaya UI tidak kosong.
          return parsed.copyWith(
            fileUrl: parsed.fileUrl.isNotEmpty ? parsed.fileUrl : fileUrl,
            jobTitle:
                parsed.jobTitle.isNotEmpty ? parsed.jobTitle : jobTitle,
            description: parsed.description.isNotEmpty
                ? parsed.description
                : description,
            thumbnailUrl: parsed.thumbnailUrl.isNotEmpty
                ? parsed.thumbnailUrl
                : (thumbnailPortfolio ?? ''),
            countViewPortfolio: parsed.countViewPortfolio,
          );
        }
      }
      throw Exception(
        decoded?['message']?.toString() ??
            'Portofolio berhasil dibuat tetapi data tidak valid.',
      );
    }

    throw Exception(
      decoded?['message']?.toString() ??
          'Gagal membuat portofolio (${response.statusCode}).',
    );
  }
}