import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import '../../core/config.dart';
import '../user_config/sessions_service.dart';

/// Model hasil pencarian kontak.
class ContactSearchResult {
  final String id;
  final String username;
  final String? photoUrl;
  final String? bio;

  const ContactSearchResult({
    required this.id,
    required this.username,
    this.photoUrl,
    this.bio,
  });

  factory ContactSearchResult.fromJson(Map<String, dynamic> json) {
    return ContactSearchResult(
      id: json['id']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      photoUrl: (json['photoUrl']?.toString().trim().isEmpty ?? true)
          ? null
          : json['photoUrl'].toString().trim(),
      bio: (json['bio']?.toString().trim().isEmpty ?? true)
          ? null
          : json['bio'].toString().trim(),
    );
  }
}

class SearchContactService {
  final SessionService _sessionService;

  SearchContactService({SessionService? sessionService})
      : _sessionService = sessionService ?? SessionService();

  static const int _maxQueryLength = 30;
  static const int _defaultLimit = 20;

  /// Cari kontak berdasarkan [query].
  ///
  /// - `q` kosong atau > 30 karakter → langsung return `[]` (tanpa request).
  /// - Guest (tanpa access token) tetap boleh, tapi server yang menangani filter.
  /// - Jika access token expired → coba refresh via [SessionService] dulu,
  ///   baru retry sekali.
  Future<List<ContactSearchResult>> searchContacts({
    required String query,
    int limit = _defaultLimit,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty || trimmed.length > _maxQueryLength) {
      return const [];
    }

    final safeLimit = limit.clamp(1, 50);

    // Guest tetap diperbolehkan → token nullable.
    String? accessToken = await _sessionService.getAccessToken();

    // Coba request pertama.
    var response = await _requestContacts(
      query: trimmed,
      limit: safeLimit,
      accessToken: accessToken,
    );

    // Jika token ada dan expired → refresh lalu retry sekali.
    if (response.statusCode == 401 && accessToken != null) {
      try {
        await _sessionService.refreshToken();
        accessToken = await _sessionService.getAccessToken();
      } catch (_) {
        // Refresh gagal → biarkan fallback ke guest request.
        accessToken = null;
      }

      response = await _requestContacts(
        query: trimmed,
        limit: safeLimit,
        accessToken: accessToken,
      );
    }

    if (response.statusCode != 200) {
      throw Exception(
        'Gagal mencari kontak (${response.statusCode}).',
      );
    }

    final decoded = _decode(response.body);
    if (decoded['status'] != 'success') {
      throw Exception(
        decoded['message']?.toString() ?? 'Gagal mencari kontak.',
      );
    }

    final data = decoded['data'];
    if (data is! List) {
      return const [];
    }

    return data
        .whereType<Map<String, dynamic>>()
        .map(ContactSearchResult.fromJson)
        .where((c) => c.id.isNotEmpty && c.username.isNotEmpty)
        .toList(growable: false);
  }

  Future<http.Response> _requestContacts({
    required String query,
    required int limit,
    String? accessToken,
  }) {
    final uri = Uri.parse(
      '${Search.searchUrl}${Search.contactEndpoint}',
    ).replace(queryParameters: {
      'q': query,
      'limit': '$limit',
    });

    final headers = <String, String>{
      'Accept': 'application/json',
    };
    if (accessToken != null && accessToken.trim().isNotEmpty) {
      headers['Authorization'] = 'Bearer ${accessToken.trim()}';
    }

    return http
        .get(uri, headers: headers)
        .timeout(const Duration(seconds: 10));
  }

  Map<String, dynamic> _decode(String body) {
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
}