import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalizationService {
  static const String _languageKey = 'language_code';
  static const String _defaultLanguage = 'en';
  
  Map<String, dynamic> _localizedValues = {};
  String _currentLanguage = _defaultLanguage;

  static final LocalizationService _instance = LocalizationService._internal();
  factory LocalizationService() => _instance;
  LocalizationService._internal();

  Future<void> loadLanguage(String languageCode) async {
    _currentLanguage = languageCode;
    await _loadLocalizedValues();
    await _saveLanguagePreference(languageCode);
  }

  Future<void> _loadLocalizedValues() async {
    try {
      final String jsonString = await rootBundle.loadString(
        'assets/translations/$_currentLanguage.json',
      );
      _localizedValues = json.decode(jsonString);
    } catch (e) {
      // Fallback to English if current language fails
      if (_currentLanguage != 'en') {
        _currentLanguage = 'en';
        final String jsonString = await rootBundle.loadString(
          'assets/translations/en.json',
        );
        _localizedValues = json.decode(jsonString);
      }
    }
  }

  Future<void> _saveLanguagePreference(String languageCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, languageCode);
  }

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLanguage = prefs.getString(_languageKey) ?? _defaultLanguage;
    await loadLanguage(savedLanguage);
  }

  Future<void> setLanguage(String languageCode) async {
    await loadLanguage(languageCode);
  }

  String translate(String key) {
    return _localizedValues[key] ?? key;
  }

  String get currentLanguage => _currentLanguage;

  List<String> get supportedLanguages => ['en', 'ru'];

  String getLanguageName(String languageCode) {
    switch (languageCode) {
      case 'en':
        return 'English';
      case 'ru':
        return 'Русский';
      default:
        return languageCode;
    }
  }
}

