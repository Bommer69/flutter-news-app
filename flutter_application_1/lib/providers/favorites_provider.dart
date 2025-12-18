import 'package:flutter/material.dart';
import '../models/article.dart';
import '../services/storage_service.dart';

class FavoritesProvider extends ChangeNotifier {
  final StorageService _storageService = StorageService();
  List<Article> _favorites = [];

  List<Article> get favorites => _favorites;

  Future<void> loadFavorites() async {
    _favorites = await _storageService.getFavorites();
    notifyListeners();
  }

  Future<void> removeFavorite(Article article) async {
    await _storageService.removeFavorite(article.url);
    _favorites.removeWhere((a) => a.url == article.url);
    notifyListeners();
  }
}