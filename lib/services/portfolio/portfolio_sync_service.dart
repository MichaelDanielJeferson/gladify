// services/portfolio/portfolio_sync_service.dart
import 'package:flutter/foundation.dart' show kDebugMode;
import '../user/user_service.dart';
import 'portfolio_session.dart';

class PortfolioSyncService {
  PortfolioSyncService._();
  static final PortfolioSyncService instance = PortfolioSyncService._();

  Future<void>? _bootstrapFuture;

  /// Dipanggil saat app start (background). Aman dipanggil berkali-kali.
  Future<void> bootstrap({bool force = false}) async {
    if (_bootstrapFuture != null && !force) return _bootstrapFuture;
    _bootstrapFuture = _doBootstrap(force: force);
    try {
      await _bootstrapFuture;
    } finally {
      _bootstrapFuture = null;
    }
  }

  Future<void> _doBootstrap({required bool force}) async {
    try {
      final userId = await UserService().getUserId();
      if (userId == null || userId.trim().isEmpty) {
        if (kDebugMode) print('PORTFOLIO SYNC: user belum login, skip.');
        return;
      }
      await PortfolioSession.instance.load(
        userId,
        force: force,
      );
      if (kDebugMode) {
        print('PORTFOLIO SYNC OK: ${PortfolioSession.instance.items.length} item');
      }
    } catch (e) {
      if (kDebugMode) print('PORTFOLIO SYNC ERROR: $e');
    }
  }
}