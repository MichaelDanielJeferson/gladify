import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/config.dart';
import '../comments/comments_session.dart';

class SessionService {
  static const String tokenKey = 'token';
  static const String refreshTokenKey = 'refreshToken';
  static const String sessionIdKey = 'sessionId';
  static const String userIdKey = 'userId';

  Future<void>? _refreshFuture;

  Future<void> initializeSession() async {
    final prefs = await SharedPreferences.getInstance();
    final accessToken = prefs.getString(tokenKey);
    if (!_hasValue(accessToken)) {
      throw Exception(
        'Access token tidak ditemukan. Silakan login kembali.',
      );
    }
    print('========================================');
    print('INITIALIZE SESSION');
    print('========================================');
    final response = await _getSessions(accessToken!.trim());
    print('Initialize session status: ${response.statusCode}');
    if (response.statusCode == 401) {
      print('Access token expired saat initialize session.');
      print('Melakukan refresh token...');
      await refreshToken();
      await _syncCurrentSession();
      return;
    }
    if (response.statusCode == 403) {
      throw Exception(
        'Akses session ditolak oleh server (403).',
      );
    }
    if (response.statusCode != 200) {
      throw Exception(
        'Gagal mendapatkan session (${response.statusCode}).',
      );
    }
    final decoded = _decodeResponse(response.body);
    if (decoded['status'] != 'success') {
      throw Exception(
        decoded['message']?.toString() ?? 'Gagal mendapatkan session.',
      );
    }
    final data = decoded['data'];
    if (data is! List) {
      throw Exception(
        'Data sessions tidak valid.',
      );
    }
    final currentSession = _findCurrentSession(data);
    if (currentSession == null) {
      throw Exception(
        'Current session tidak ditemukan.',
      );
    }
    final sessionId = currentSession['sessionId']?.toString();
    if (!_hasValue(sessionId)) {
      throw Exception(
        'Session ID tidak ditemukan.',
      );
    }
    await prefs.setString(
      sessionIdKey,
      sessionId!.trim(),
    );
    print('SESSION INITIALIZED');
    print('Session ID: ${sessionId.trim()}');
  }

  Future<void> ensureValidSession() async {
    final prefs = await SharedPreferences.getInstance();
    final accessToken = prefs.getString(tokenKey);
    if (!_hasValue(accessToken)) {
      throw Exception(
        'Access token tidak ditemukan. Silakan login kembali.',
      );
    }
    print('========================================');
    print('CHECK SESSION');
    print('========================================');
    final response = await _getSessions(accessToken!.trim());
    print('Sessions status: ${response.statusCode}');
    if (response.statusCode == 401) {
      print('========================================');
      print('ACCESS TOKEN EXPIRED / INVALID');
      print('Melakukan refresh token...');
      print('========================================');
      await refreshToken();
      await _syncCurrentSession();
      print('========================================');
      print('SESSION BERHASIL DIPERBARUI');
      print('========================================');
      return;
    }
    if (response.statusCode == 403) {
      throw Exception(
        'Akses session ditolak oleh server (403).',
      );
    }
    if (response.statusCode != 200) {
      throw Exception(
        'Gagal mengecek session (${response.statusCode}).',
      );
    }
    final decoded = _decodeResponse(response.body);
    if (decoded['status'] != 'success') {
      throw Exception(
        decoded['message']?.toString() ?? 'Gagal mengecek session.',
      );
    }
    final data = decoded['data'];
    if (data is! List) {
      throw Exception(
        'Data sessions tidak valid.',
      );
    }
    final currentSession = _findCurrentSession(data);
    if (currentSession == null) {
      throw Exception(
        'Current session tidak ditemukan.',
      );
    }
    final serverSessionId = currentSession['sessionId']?.toString();
    if (!_hasValue(serverSessionId)) {
      throw Exception(
        'Session ID dari server tidak ditemukan.',
      );
    }
    final localSessionId = prefs.getString(sessionIdKey);
    print('========================================');
    print('SESSION COMPARISON');
    print('========================================');
    print('Local session ID : ${localSessionId ?? 'null'}');
    print('Server session ID: $serverSessionId');
    print('========================================');
    if (!_hasValue(localSessionId)) {
      await prefs.setString(
        sessionIdKey,
        serverSessionId!.trim(),
      );
      print('Session ID lokal belum ada.');
      print('Session ID berhasil disimpan.');
      return;
    }
    if (serverSessionId!.trim() != localSessionId!.trim()) {
      print('========================================');
      print('SESSION ID BERBEDA');
      print('Sinkronisasi session ID...');

      await prefs.setString(
        sessionIdKey,
        serverSessionId.trim(),
      );
      print('Session ID berhasil disinkronkan.');
      return;
    }
    print('========================================');
    print('SESSION VALID');
    print('ACCESS TOKEN VALID');
    print('========================================');
  }

  Future<http.Response> _getSessions(
    String accessToken,
  ) async {
    final sessionsUrl = '${UserConfig.baseUrl}' '${UserConfig.sessionEndpoint}';
    return http.get(
      Uri.parse(sessionsUrl),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
    ).timeout(const Duration(seconds: 10));
  }

  Future<void> refreshToken() async {
    if (_refreshFuture != null) {
      print('Refresh token sedang berjalan. ' 'Menunggu proses sebelumnya...');
      await _refreshFuture;
      return;
    }
    _refreshFuture = _performRefreshToken();
    try {
      await _refreshFuture;
    } finally {
      _refreshFuture = null;
    }
  }

  Future<void> _performRefreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    final oldRefreshToken = prefs.getString(refreshTokenKey);
    if (!_hasValue(oldRefreshToken)) {
      print('========================================');
      print('REFRESH TOKEN TIDAK DITEMUKAN');
      print('========================================');
      await clearSession();
      throw Exception(
        'Refresh token tidak ditemukan. ' 'Silakan login kembali.',
      );
    }
    print('========================================');
    print('REFRESH TOKEN');
    print('========================================');
    print('Refresh token exists: true');
    print('Refresh token length: ' '${oldRefreshToken!.trim().length}');
    print('========================================');
    final refreshUrl = '${UserConfig.baseUrl}' '${UserConfig.tokenEndpoint}';
    late http.Response response;
    try {
      response = await http.post(
        Uri.parse(refreshUrl),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'token': oldRefreshToken.trim(),
        }),
      ).timeout(const Duration(seconds: 10));
    } catch (e) {
      throw Exception(
        'Tidak dapat terhubung ke server ' 'saat refresh token.',
      );
    }
    print('Refresh status: ${response.statusCode}');
    print('Refresh response: ${response.body}');
    if (response.statusCode == 401 || response.statusCode == 403) {
      print('========================================');
      print('REFRESH TOKEN INVALID');
      print('Melakukan logout total...');
      print('========================================');
      await clearSession();
      throw Exception(
        'Refresh token sudah tidak valid. ' 'Silakan login kembali.',
      );
    }
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(
        'Refresh token gagal (${response.statusCode}).',
      );
    }
    final decoded = _decodeResponse(response.body);
    if (decoded['status'] != 'success') {
      throw Exception(
        decoded['message']?.toString() ?? 'Refresh token gagal.',
      );
    }
    final data = decoded['data'];
    if (data is! Map<String, dynamic>) {
      throw Exception(
        'Data refresh token tidak valid.',
      );
    }
    final newAccessToken = data['accessToken']?.toString();
    final newRefreshToken = data['refreshToken']?.toString();
    if (!_hasValue(newAccessToken)) {
      throw Exception(
        'Access token baru tidak ditemukan.',
      );
    }
    if (!_hasValue(newRefreshToken)) {
      throw Exception(
        'Refresh token baru tidak ditemukan.',
      );
    }
    final cleanAccessToken = newAccessToken!.trim();
    final cleanRefreshToken = newRefreshToken!.trim();
    final accessSaved = await prefs.setString(
      tokenKey,
      cleanAccessToken,
    );
    if (!accessSaved) {
      throw Exception(
        'Gagal menyimpan access token baru.',
      );
    }
    final refreshSaved = await prefs.setString(
      refreshTokenKey,
      cleanRefreshToken,
    );
    if (!refreshSaved) {
      await clearSession();
      throw Exception(
        'Gagal menyimpan refresh token baru. ' 'Silakan login kembali.',
      );
    }
    print('========================================');
    print('TOKEN ROTATION SUCCESS');
    print('========================================');
    print('Access token berhasil disimpan.');
    print('Refresh token berhasil disimpan.');
    print('Access token length: ' '${cleanAccessToken.length}');
    print('Refresh token length: ' '${cleanRefreshToken.length}');
    print('========================================');
  }

  Future<void> _syncCurrentSession() async {
    final prefs = await SharedPreferences.getInstance();
    final accessToken = prefs.getString(tokenKey);
    if (!_hasValue(accessToken)) {
      throw Exception(
        'Access token tidak ditemukan setelah refresh.',
      );
    }
    print('========================================');
    print('SYNC CURRENT SESSION');
    print('========================================');
    final response = await _getSessions(accessToken!.trim());
    print('Sync session status: ' '${response.statusCode}');
    if (response.statusCode == 401) {
      throw Exception(
        'Access token baru ditolak oleh server.',
      );
    }
    if (response.statusCode == 403) {
      throw Exception(
        'Akses session ditolak setelah refresh (403).',
      );
    }
    if (response.statusCode != 200) {
      throw Exception(
        'Gagal mendapatkan session setelah refresh ' '(${response.statusCode}).',
      );
    }
    final decoded = _decodeResponse(response.body);
    if (decoded['status'] != 'success') {
      throw Exception(
        decoded['message']?.toString() ?? 'Gagal mendapatkan session.',
      );
    }
    final data = decoded['data'];
    if (data is! List) {
      throw Exception(
        'Data sessions tidak valid.',
      );
    }
    final currentSession = _findCurrentSession(data);
    if (currentSession == null) {
      throw Exception(
        'Current session tidak ditemukan.',
      );
    }
    final sessionId = currentSession['sessionId']?.toString();
    if (!_hasValue(sessionId)) {
      throw Exception(
        'Session ID tidak ditemukan.',
      );
    }
    await prefs.setString(
      sessionIdKey,
      sessionId!.trim(),
    );
    print('SESSION BERHASIL DISINKRONKAN');
    print('Session ID: ${sessionId.trim()}');
  }

  Map<String, dynamic>? _findCurrentSession(
    List data,
  ) {
    for (final item in data) {
      if (item is Map<String, dynamic>) {
        if (item['isCurrent'] == true) {
          return item;
        }
      }
    }
    return null;
  }

  Future<void> saveUserId(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(userIdKey, userId.trim());
    print('USER ID SAVED: ${userId.trim()}');
  }

  Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString(userIdKey);
    if (!_hasValue(id)) return null;
    return id!.trim();
  }

  /// HANYA SATU method clearSession (yang ini).
  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(tokenKey);
    await prefs.remove(refreshTokenKey);
    await prefs.remove(sessionIdKey);
    await prefs.remove(userIdKey);

    // Bersihkan cache komentar
    CommentsSession.instance.clear();

    print('========================================');
    print('LOCAL SESSION CLEARED');
    print('========================================');
  }

  Future<String?> getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(tokenKey);
    if (!_hasValue(token)) {
      return null;
    }
    return token!.trim();
  }

  Future<String?> getRefreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    final refreshToken = prefs.getString(refreshTokenKey);
    if (!_hasValue(refreshToken)) {
      return null;
    }
    return refreshToken!.trim();
  }

  Future<String?> getSessionId() async {
    final prefs = await SharedPreferences.getInstance();
    final sessionId = prefs.getString(sessionIdKey);
    if (!_hasValue(sessionId)) {
      return null;
    }
    return sessionId!.trim();
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final accessToken = prefs.getString(tokenKey);
    final refreshToken = prefs.getString(refreshTokenKey);
    return _hasValue(accessToken) && _hasValue(refreshToken);
  }

  Map<String, dynamic> _decodeResponse(
    String body,
  ) {
    try {
      final json = jsonDecode(body);
      if (json is! Map<String, dynamic>) {
        throw Exception();
      }
      return json;
    } catch (_) {
      throw Exception(
        'Response server tidak valid.',
      );
    }
  }

  bool _hasValue(String? value) {
    return value != null && value.trim().isNotEmpty;
  }
}