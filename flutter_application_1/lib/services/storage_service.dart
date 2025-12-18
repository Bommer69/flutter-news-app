import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/article.dart';
import '../models/reading_preferences.dart';

class StorageService {
  static const String _favoritesKey = 'favorites';

  // ===== FAVORITES - sử dụng SharedPreferences để hỗ trợ web =====
  Future<void> addFavorite(Article article) async {
    final sp = await SharedPreferences.getInstance();
    final favorites = await getFavorites();
    
    // Kiểm tra nếu đã có thì không thêm
    if (!favorites.any((a) => a.url == article.url)) {
      favorites.add(article);
      await _saveFavorites(sp, favorites);
    }
  }

  Future<void> removeFavorite(String url) async {
    final sp = await SharedPreferences.getInstance();
    final favorites = await getFavorites();
    favorites.removeWhere((a) => a.url == url);
    await _saveFavorites(sp, favorites);
  }

  Future<List<Article>> getFavorites() async {
    final sp = await SharedPreferences.getInstance();
    final jsonString = sp.getString(_favoritesKey);
    
    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }
    
    try {
      final List<dynamic> jsonList = json.decode(jsonString);
      return jsonList.map((j) => Article.fromMap(j as Map<String, dynamic>)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<bool> isFavorite(String url) async {
    final favorites = await getFavorites();
    return favorites.any((a) => a.url == url);
  }

  Future<void> _saveFavorites(SharedPreferences sp, List<Article> favorites) async {
    final jsonList = favorites.map((a) => a.toMap()).toList();
    await sp.setString(_favoritesKey, json.encode(jsonList));
  }

  // ===== SHARED PREFERENCES CHO READING SETTINGS =====
  Future<void> saveReadingPreferences(ReadingPreferences prefs) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setInt('theme', prefs.theme.index);
    await sp.setDouble('fontSize', prefs.fontSize);
    await sp.setInt('fontFamily', prefs.fontFamily.index);
  }

  Future<ReadingPreferences> loadReadingPreferences() async {
    final sp = await SharedPreferences.getInstance();
    return ReadingPreferences(
      theme: ReadingTheme.values[sp.getInt('theme') ?? 0],
      fontSize: sp.getDouble('fontSize') ?? 16.0,
      fontFamily: AppFontFamily.values[sp.getInt('fontFamily') ?? 0],
    );
  }
}
