import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider with ChangeNotifier {
  Locale _currentLocale = const Locale('ar', 'SA');

  Locale get currentLocale => _currentLocale;
  bool get isArabic => _currentLocale.languageCode == 'ar';

  LanguageProvider() {
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final languageCode = prefs.getString('language_code') ?? 'ar';
      final countryCode = prefs.getString('country_code') ?? 'SA';
      
      _currentLocale = Locale(languageCode, countryCode);
      notifyListeners();
    } catch (e) {
      print('Error loading language: $e');
    }
  }

  Future<void> changeLanguage(Locale locale) async {
    try {
      _currentLocale = locale;
      notifyListeners();
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('language_code', locale.languageCode);
      await prefs.setString('country_code', locale.countryCode ?? '');
    } catch (e) {
      print('Error changing language: $e');
    }
  }

  void toggleLanguage() {
    final newLocale = _currentLocale.languageCode == 'ar' 
        ? const Locale('en', 'US')
        : const Locale('ar', 'SA');
    changeLanguage(newLocale);
  }
}