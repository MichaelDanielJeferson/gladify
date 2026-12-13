import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart' show kIsWeb, debugPrint;
import 'package:path_provider/path_provider.dart';

class VideoCacheHelper {
  static const String _cacheFolder = 'video_pool_cache';

  static Future<String?> getCachedVideoPath(String key) async {
    if (kIsWeb) return null;
    if (key.isEmpty) return null;
    try {
      final cacheDir = await getTemporaryDirectory();
      final dir = Directory('${cacheDir.path}/$_cacheFolder');
      if (!await dir.exists()) return null;
      final keyHash = md5.convert(utf8.encode(key)).toString();
      final files = await dir.list().toList();
      for (final entity in files) {
        if (entity is! File) continue;
        final name = entity.path;
        final match = name.contains(key) || name.contains(keyHash);
        if (!match) continue;
        final stat = await entity.stat();
        if (stat.size > 1024) {
          return entity.path;
        }
      }
      return null;
    } catch (e) {
      debugPrint('VideoCacheHelper error: $e');
      return null;
    }
  }

  static Future<bool> isOnline() async {
    if (kIsWeb) return true;
    try {
      final result = await InternetAddress.lookup('example.com')
          .timeout(const Duration(seconds: 2));
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }
}