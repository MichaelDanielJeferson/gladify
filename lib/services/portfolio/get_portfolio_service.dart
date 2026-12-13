// lib/services/portfolio/get_portfolio_service.dart
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import '../../core/config.dart';
import '../user_config/sessions_service.dart';

class PortfolioItem {
  final String id;
  final String userId;
  final String fileUrl;
  final String thumbnailUrl;
  final String jobTitle;
  final String description;
  final int countViewPortfolio;
  final String? createdAt;

  const PortfolioItem({
    required this.id,
    required this.userId,
    required this.fileUrl,
    required this.thumbnailUrl,
    required this.jobTitle,
    required this.description,
    required this.countViewPortfolio,
    this.createdAt,
  });

  factory PortfolioItem.fromJson(Map<String, dynamic> json) {
    // Bisa berupa { ...portfolio... } atau dibungkus { data: { ... } }.
    final source = (json['data'] is Map<String, dynamic>)
        ? json['data'] as Map<String, dynamic>
        : json;

    // Backend kadang pakai snake_case. Cover semua varian.
    String pickStr(List<String> keys) {
      for (final k in keys) {
        final v = source[k];
        if (v != null && v.toString().trim().isNotEmpty) {
          return v.toString().trim();
        }
      }
      return '';
    }

    int pickInt(List<String> keys) {
      for (final k in keys) {
        final v = source[k];
        if (v is int) return v;
        if (v is num) return v.toInt();
        final parsed = int.tryParse(v?.toString() ?? '');
        if (parsed != null) return parsed;
      }
      return 0;
    }

    return PortfolioItem(
      id: pickStr(['id']),
      userId: pickStr(['userId', 'user_id']),
      fileUrl: pickStr(['fileUrl', 'file_url']),
      thumbnailUrl: pickStr([
        'thumbnailPortfolio',
        'thumbnail_portfolio',
        'thumbnail',
      ]),
      jobTitle: pickStr(['jobTitle', 'job_title']),
      description: pickStr(['description']),
      countViewPortfolio: pickInt([
        'countViewPortfolio',
        'count_view_portfolio',
        'countView',
        'views',
      ]),
      createdAt: source['createdAt']?.toString() ??
          source['created_at']?.toString(),
    );
  }

  PortfolioItem copyWith({
    String? id,
    String? userId,
    String? fileUrl,
    String? thumbnailUrl,
    String? jobTitle,
    String? description,
    int? countViewPortfolio,
    String? createdAt,
  }) {
    return PortfolioItem(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      fileUrl: fileUrl ?? this.fileUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      jobTitle: jobTitle ?? this.jobTitle,
      description: description ?? this.description,
      countViewPortfolio: countViewPortfolio ?? this.countViewPortfolio,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

/// Hasil lengkap dari GET /portfolios/user/{userId} — termasuk meta pagination.
class PortfolioPage {
  final List<PortfolioItem> items;
  final int page;
  final int limit;
  final int totalItems;
  final int totalPages;

  const PortfolioPage({
    required this.items,
    required this.page,
    required this.limit,
    required this.totalItems,
    required this.totalPages,
  });

  bool get hasMore => page < totalPages;
}

class GetPortfolioService {
  final SessionService _sessionService = SessionService();

  Future<PortfolioPage> getPortfolioPage(
    String userId, {
    int page = 1,
    int limit = 10,
    bool forceRefreshToken = false,
  }) async {
    final cleanId = userId.trim();
    if (cleanId.isEmpty) {
      throw Exception('User ID tidak valid.');
    }
    if (forceRefreshToken) {
      await _sessionService.refreshToken();
    } else {
      await _sessionService.ensureValidSession();
    }
    final token = await _sessionService.getAccessToken();
    if (token == null || token.isEmpty) {
      throw Exception('Access token tidak ditemukan. Silakan login kembali.');
    }

    final path = Portfolios.getPortEndpoint.replaceFirst(
      '{userId}',
      cleanId,
    );
    final uri = Uri.parse('${Portfolios.portfolioUrl}$path').replace(
      queryParameters: {
        'page': page.toString(),
        'limit': limit.toString(),
      },
    );
    if (kDebugMode) {
      print('GET PORTFOLIO: $uri');
    }

    try {
      final response = await Dio().getUri(
        uri,
        options: Options(
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
          validateStatus: (_) => true,
        ),
      );
      final status = response.statusCode ?? 0;
      if (status == 401) {
        if (kDebugMode) print('PORTFOLIO 401 -> refresh & retry');
        return getPortfolioPage(
          userId,
          page: page,
          limit: limit,
          forceRefreshToken: true,
        );
      }
      if (status == 403) {
        throw Exception('Akses portfolio ditolak (403).');
      }
      if (status != 200 && status != 201) {
        throw Exception('Gagal memuat portfolio ($status).');
      }

      final body = response.data;
      final Map<String, dynamic> decoded = body is String
          ? jsonDecode(body) as Map<String, dynamic>
          : body as Map<String, dynamic>;

      if (decoded['status'] != 'success') {
        throw Exception(
          decoded['message']?.toString() ?? 'Gagal memuat portfolio.',
        );
      }

      final rawData = decoded['data'];
      final List<dynamic> list;
      if (rawData is List) {
        list = rawData;
      } else if (rawData is Map<String, dynamic> && rawData['data'] is List) {
        list = rawData['data'] as List<dynamic>;
      } else {
        list = const [];
      }

      final items = list
          .whereType<Map<String, dynamic>>()
          .map(PortfolioItem.fromJson)
          .toList(growable: false);

      // Parse meta pagination.
      final meta = decoded['meta'];
      final metaMap = meta is Map<String, dynamic> ? meta : const <String, dynamic>{};

      int readMetaInt(String key, int fallback) {
        final v = metaMap[key];
        if (v is int) return v;
        if (v is num) return v.toInt();
        return int.tryParse(v?.toString() ?? '') ?? fallback;
      }

      final serverPage = readMetaInt('page', page);
      final serverLimit = readMetaInt('limit', limit);
      final totalItems = readMetaInt('totalItems', items.length);
      final totalPages = readMetaInt(
        'totalPages',
        // Fallback kalau meta totalPages tidak ada.
        (items.length < serverLimit) ? serverPage : serverPage + 1,
      );

      return PortfolioPage(
        items: items,
        page: serverPage,
        limit: serverLimit,
        totalItems: totalItems,
        totalPages: totalPages,
      );
    } on DioException catch (e) {
      throw Exception(
        'Tidak dapat terhubung ke server portfolio: ${e.message}',
      );
    }
  }

  /// Wrapper yang hanya return list item (kompatibel dengan kode lama).
  Future<List<PortfolioItem>> getPortfolios(
    String userId, {
    int page = 1,
    int limit = 10,
    bool forceRefreshToken = false,
  }) async {
    final result = await getPortfolioPage(
      userId,
      page: page,
      limit: limit,
      forceRefreshToken: forceRefreshToken,
    );
    return result.items;
  }
}