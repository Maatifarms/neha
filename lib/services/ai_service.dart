import 'package:cloud_functions/cloud_functions.dart';

class AiService {
  static final AiService _instance = AiService._internal();
  factory AiService() => _instance;
  AiService._internal();

  final _functions = FirebaseFunctions.instance;

  Future<Map<String, dynamic>> analyzeMedicalReport(String ocrText, String language) async {
    final callable = _functions.httpsCallable('analyzeReport');
    final result = await callable.call({'text': ocrText, 'language': language});
    return Map<String, dynamic>.from(result.data as Map);
  }

  Future<Map<String, dynamic>> getDiseaseKnowledge(String disease, String language) async {
    try {
      final callable = _functions.httpsCallable('getDiseaseKnowledge');
      final result = await callable.call({'disease': disease, 'language': language});
      return Map<String, dynamic>.from(result.data as Map);
    } catch (e) {
      return {};
    }
  }
}
