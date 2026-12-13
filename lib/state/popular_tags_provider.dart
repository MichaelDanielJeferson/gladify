// lib/state/popular_tags_provider.dart

import 'package:flutter/foundation.dart';
import '../services/search/popular_service.dart';

class PopularTagsProvider extends ChangeNotifier {
  List<PopularTag> _tags = const [];
  bool _isLoading = false;
  String? _error;
  bool _hasLoaded = false;

  List<PopularTag> get tags => _tags;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasLoaded => _hasLoaded;

  Future<void> load() async {
    if (_isLoading) return;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await PopularService.instance.fetchPopularTags();
      _tags = result;
      _hasLoaded = true;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    _hasLoaded = false;
    await load();
  }
}