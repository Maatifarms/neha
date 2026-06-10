import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/localization.dart';

class LanguageProvider extends ChangeNotifier {
  String _selectedLanguageCode = 'hi'; 
  AppLocalization? _locale;
  
  String get selectedLanguageCode => _selectedLanguageCode;
  
  // Return the loaded locale object, or create a new one if not yet loaded
  AppLocalization get locale => _locale ?? AppLocalization(_selectedLanguageCode);

  LanguageProvider() {
    _loadSelectedLanguage();
  }

  Future<void> _loadSelectedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    _selectedLanguageCode = prefs.getString('language_code') ?? 'hi';
    _locale = AppLocalization(_selectedLanguageCode);
    await _locale!.load();
    notifyListeners();
  }

  Future<void> setLanguage(String languageCode) async {
    _selectedLanguageCode = languageCode;
    _locale = AppLocalization(_selectedLanguageCode);
    await _locale!.load();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language_code', languageCode);
    notifyListeners();
  }
}
