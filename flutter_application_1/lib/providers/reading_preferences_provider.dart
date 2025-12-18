import 'package:flutter/material.dart';
import '../models/reading_preferences.dart';
import '../services/storage_service.dart';

class ReadingPreferencesProvider extends ChangeNotifier {
  final StorageService _storageService = StorageService();
  ReadingPreferences _preferences = ReadingPreferences();

  ReadingPreferences get preferences => _preferences;

  Future<void> loadPreferences() async {
    _preferences = await _storageService.loadReadingPreferences();
    notifyListeners();
  }

  Future<void> setTheme(ReadingTheme theme) async {
    _preferences = _preferences.copyWith(theme: theme);
    await _storageService.saveReadingPreferences(_preferences);
    notifyListeners();
  }

  Future<void> setFontSize(double size) async {
    _preferences = _preferences.copyWith(fontSize: size.clamp(12.0, 28.0));
    await _storageService.saveReadingPreferences(_preferences);
    notifyListeners();
  }

  Future<void> setFontFamily(AppFontFamily fontFamily) async {
    _preferences = _preferences.copyWith(fontFamily: fontFamily);
    await _storageService.saveReadingPreferences(_preferences);
    notifyListeners();
  }
}