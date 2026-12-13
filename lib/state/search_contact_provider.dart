// lib/state/contact_search_provider.dart

import 'dart:async';
import 'package:flutter/foundation.dart';
import '../services/search/search_contact_service.dart';

enum ContactSearchStatus { idle, loading, success, error }

class ContactSearchProvider extends ChangeNotifier {
  ContactSearchProvider({SearchContactService? service})
      : _service = service ?? SearchContactService();

  final SearchContactService _service;

  static const Duration _debounce = Duration(milliseconds: 300);

  ContactSearchStatus _status = ContactSearchStatus.idle;
  List<ContactSearchResult> _results = const [];
  String _error = '';
  String _query = '';
  int _requestId = 0;
  Timer? _debounceTimer;

  ContactSearchStatus get status => _status;
  List<ContactSearchResult> get results => _results;
  String get error => _error;
  String get query => _query;

  bool get isLoading => _status == ContactSearchStatus.loading;
  bool get hasQuery => _query.isNotEmpty;

  /// Dipanggil dari listener SearchBox.
  void onQueryChanged(String raw) {
    final trimmed = raw.trim();

    // Kosongkan → reset, sembunyikan hasil.
    if (trimmed.isEmpty) {
      _debounceTimer?.cancel();
      _requestId++;
      _query = '';
      _results = const [];
      _error = '';
      _status = ContactSearchStatus.idle;
      notifyListeners();
      return;
    }

    // > 30 char → anggap kosong (sesuai spec API).
    if (trimmed.length > 30) {
      _debounceTimer?.cancel();
      _requestId++;
      _query = trimmed;
      _results = const [];
      _error = '';
      _status = ContactSearchStatus.success;
      notifyListeners();
      return;
    }

    _query = trimmed;
    _debounceTimer?.cancel();
    _debounceTimer = Timer(_debounce, () => _fetch(trimmed));
    // Tampilkan loading segera agar UX responsif.
    _status = ContactSearchStatus.loading;
    notifyListeners();
  }

  Future<void> _fetch(String query) async {
    final id = ++_requestId;
    _status = ContactSearchStatus.loading;
    _error = '';
    notifyListeners();

    try {
      final result = await _service.searchContacts(query: query);

      // Buang hasil jika sudah ada request lebih baru.
      if (id != _requestId) return;

      _results = result;
      _status = ContactSearchStatus.success;
    } catch (e) {
      if (id != _requestId) return;
      _results = const [];
      _error = e.toString().replaceFirst('Exception: ', '');
      _status = ContactSearchStatus.error;
    } finally {
      if (id == _requestId) notifyListeners();
    }
  }

  /// Retry manual dari tombol "Coba lagi".
  void retry() {
    if (_query.isEmpty || _query.length > 30) return;
    _fetch(_query);
  }

  void clear() {
    _debounceTimer?.cancel();
    _requestId++;
    _query = '';
    _results = const [];
    _error = '';
    _status = ContactSearchStatus.idle;
    notifyListeners();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}