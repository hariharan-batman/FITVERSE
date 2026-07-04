import 'package:flutter/foundation.dart';

import '../services/news_service.dart';

class NewsProvider extends ChangeNotifier {
  List<Map<String, dynamic>> _articles = [];
  bool _isLoading = false;
  String? _error;

  List<Map<String, dynamic>> get articles => _articles;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchNews() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final service = NewsService();
      _articles = await service.fetchFitnessNews();
      if (_articles.isEmpty) {
        _articles = service.getOfflineFallbackArticles();
      }
    } catch (_) {
      _error = 'Could not load news';
      _articles = NewsService().getOfflineFallbackArticles();
    }

    _isLoading = false;
    notifyListeners();
  }
}
