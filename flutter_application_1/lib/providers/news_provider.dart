import 'package:flutter/material.dart';
import '../models/article.dart';
import '../services/news_api_service.dart';
import '../services/storage_service.dart';

enum LoadingState { initial, loading, loaded, error }

class NewsProvider extends ChangeNotifier {
  final NewsApiService _apiService = NewsApiService();
  final StorageService _storageService = StorageService();

  List<Article> _articles = [];
  LoadingState _state = LoadingState.initial;
  String _errorMessage = '';

  List<Article> get articles => _articles;
  LoadingState get state => _state;
  String get errorMessage => _errorMessage;

  Future<void> loadNews() async {
    _state = LoadingState.loading;
    notifyListeners();

    try {
      _articles = await _apiService.getTopHeadlines();
      
      // Kiểm tra favorites
      for (var article in _articles) {
        article.isFavorite = await _storageService.isFavorite(article.url);
      }
      
      _state = LoadingState.loaded;
    } catch (e) {
      _state = LoadingState.error;
      _errorMessage = e.toString();
    }
    
    notifyListeners();
  }

  Future<void> toggleFavorite(Article article) async {
    if (article.isFavorite) {
      await _storageService.removeFavorite(article.url);
      article.isFavorite = false;
    } else {
      await _storageService.addFavorite(article);
      article.isFavorite = true;
    }
    notifyListeners();
  }
}