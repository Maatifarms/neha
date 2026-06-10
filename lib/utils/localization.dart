import 'dart:convert';
import 'package:flutter/services.dart';

class AppLocalization {
  final String languageCode;
  Map<String, String>? _localizedValues;

  AppLocalization(this.languageCode);

  static AppLocalization of(Object? context) {
    // This is a simplified version since we are using Provider
    // In a real app, you'd use Localizations.of(...)
    throw UnimplementedError();
  }

  Future<void> load() async {
    try {
      String jsonString = await rootBundle.loadString('assets/lang/$languageCode.json');
      Map<String, dynamic> mappedJson = json.decode(jsonString);
      _localizedValues = mappedJson.map((key, value) => MapEntry(key, value.toString()));
    } catch (e) {
      // Fallback to English if loading fails
      print("Error loading localization for $languageCode: $e");
      if (languageCode != 'en') {
        await _loadFallback();
      }
    }
  }

  Future<void> _loadFallback() async {
    String jsonString = await rootBundle.loadString('assets/lang/en.json');
    Map<String, dynamic> mappedJson = json.decode(jsonString);
    _localizedValues = mappedJson.map((key, value) => MapEntry(key, value.toString()));
  }

  String translate(String key, {Map<String, String>? arguments}) {
    if (_localizedValues == null) return key;
    
    String value = _localizedValues![key] ?? key;
    
    if (arguments != null) {
      arguments.forEach((argKey, argValue) {
        value = value.replaceAll('{$argKey}', argValue);
      });
    }
    return value;
  }

  static List<Map<String, String>> get supportedLanguages => [
    {'code': 'en', 'name': 'English'},
    {'code': 'hi', 'name': 'हिन्दी (Hindi)'},
  ];
}
