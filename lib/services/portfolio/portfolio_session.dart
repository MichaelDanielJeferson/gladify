// lib/services/portfolio/portfolio_session.dart
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'delete_portfolio_service.dart';
import 'get_portfolio_service.dart';

class PortfolioSession extends ChangeNotifier {
  PortfolioSession._();
  static final PortfolioSession instance = PortfolioSession._();

  String? _ownerId;
  List<PortfolioItem> _items = const [];
  bool _isLoading = false;
  String? _error;
  int _page = 1;
  int _totalPages = 1;
  int _totalItems = 0;
  final Map<String, Uint8List> _pdfBytes = {};

  List<PortfolioItem> get items => _items;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasMore => _page < _totalPages;
  int get page => _page;
  int get totalPages => _totalPages;
  int get totalItems => _totalItems;
  String? get ownerId => _ownerId;

  bool belongsTo(String userId) =>
      _ownerId != null && _ownerId == userId.trim();

  // ===== PDF cache (fallback data lama tanpa thumbnail) =====
  void savePdfBytes(String url, Uint8List bytes) {
    if (url.isEmpty || bytes.isEmpty) return;
    _pdfBytes[url] = bytes;
    debugPrint('[PortfolioSession] pdf cached: '
        '${bytes.length} bytes untuk $url');
  }

  Uint8List? pdfBytesOf(String url) {
    if (url.isEmpty) return null;
    return _pdfBytes[url];
  }

  bool hasPdfBytes(String url) => _pdfBytes.containsKey(url);

  void resetFor(String userId) {
    if (_ownerId == userId.trim()) return;
    _ownerId = userId.trim();
    _items = const [];
    _error = null;
    _page = 1;
    _totalPages = 1;
    _totalItems = 0;
    notifyListeners();
  }

  Future<void> load(
    String userId, {
    bool force = false,
    int limit = 10,
  }) async {
    final cleanId = userId.trim();
    if (cleanId.isEmpty) return;
    if (!force && belongsTo(cleanId) && _items.isNotEmpty) {
      return;
    }
    if (!belongsTo(cleanId)) {
      resetFor(cleanId);
    }
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final service = GetPortfolioService();
      final result = await service.getPortfolioPage(
        cleanId,
        page: 1,
        limit: limit,
      );
      _ownerId = cleanId;
      _items = result.items;
      _page = result.page;
      _totalPages = result.totalPages;
      _totalItems = result.totalItems;
      _error = null;
      final validUrls = result.items.map((e) => e.fileUrl).toSet();
      _pdfBytes.removeWhere((url, _) => !validUrls.contains(url));
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      if (_items.isEmpty) _items = const [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh(String userId) => load(userId, force: true);

  /// Reload paksa dari server (best-effort). Dipanggil setelah upload
  /// sukses sebagai konfirmasi tambahan. Aman kalau gagal.
  Future<void> reloadFromServer(String userId) async {
    final cleanId = userId.trim();
    if (cleanId.isEmpty) return;
    try {
      final service = GetPortfolioService();
      final result = await service.getPortfolioPage(
        cleanId,
        page: 1,
        limit: 10,
      );
      _ownerId = cleanId;
      _items = result.items;
      _page = result.page;
      _totalPages = result.totalPages;
      _totalItems = result.totalItems;
      _error = null;
      final validUrls = result.items.map((e) => e.fileUrl).toSet();
      _pdfBytes.removeWhere((url, _) => !validUrls.contains(url));
      notifyListeners();
    } catch (e) {
      debugPrint('[PortfolioSession] reloadFromServer error: $e');
    }
  }

  /// Append item baru ke paling atas (optimistic setelah upload).
  /// Kalau id sudah ada, item di-replace. Owner otomatis diperbarui
  /// berdasarkan item.userId (kalau ada) atau forOwnerId.
  void addItem(PortfolioItem item, {String? forOwnerId}) {
    final owner = (item.userId.isNotEmpty
            ? item.userId
            : (forOwnerId ?? ''))
        .trim();
    if (owner.isNotEmpty && !belongsTo(owner)) {
      resetFor(owner);
    }
    final list = List<PortfolioItem>.from(_items);
    final existingIdx = item.id.isEmpty
        ? -1
        : list.indexWhere((e) => e.id == item.id);
    if (existingIdx >= 0) {
      list[existingIdx] = item;
    } else {
      list.insert(0, item);
    }
    _items = List<PortfolioItem>.unmodifiable(list);
    _totalItems = _items.length;
    notifyListeners();
  }

  Future<bool> deleteItem(String portfolioId) async {
    final cleanId = portfolioId.trim();
    if (cleanId.isEmpty) return false;

    int index = -1;
    PortfolioItem? removed;
    for (int i = 0; i < _items.length; i++) {
      if (_items[i].id == cleanId) {
        index = i;
        removed = _items[i];
        break;
      }
    }
    if (removed == null) return false;

    final list = List<PortfolioItem>.from(_items)..removeAt(index);
    _items = List<PortfolioItem>.unmodifiable(list);
    _totalItems = _items.length;
    notifyListeners();

    try {
      final service = DeletePortfolioService();
      final ok = await service.deletePortfolio(cleanId);
      if (!ok) {
        _restoreAt(index, removed);
        throw Exception('Gagal menghapus portfolio.');
      }
      if (removed.fileUrl.isNotEmpty) {
        _pdfBytes.remove(removed.fileUrl);
      }
      return true;
    } catch (e) {
      if (!_items.any((e2) => e2.id == cleanId)) {
        _restoreAt(index, removed);
      }
      rethrow;
    }
  }

  void _restoreAt(int index, PortfolioItem item) {
    final restored = List<PortfolioItem>.from(_items);
    final safeIndex = index.clamp(0, restored.length);
    restored.insert(safeIndex, item);
    _items = List<PortfolioItem>.unmodifiable(restored);
    _totalItems = _items.length;
    notifyListeners();
  }

  void clear() {
    _ownerId = null;
    _items = const [];
    _error = null;
    _isLoading = false;
    _page = 1;
    _totalPages = 1;
    _totalItems = 0;
    _pdfBytes.clear();
    notifyListeners();
  }
}