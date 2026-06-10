import 'package:cloud_functions/cloud_functions.dart';
import '../models/medicine.dart';
import '../utils/medical_data.dart';

class ValidationService {
  static final ValidationService _instance = ValidationService._internal();
  factory ValidationService() => _instance;
  ValidationService._internal();

  List<String> validateMedicine(String name, String patientDisease, List<Medicine> activeMeds) {
    List<String> warnings = [];

    bool isDuplicate = activeMeds.any((m) => m.name.toLowerCase() == name.toLowerCase());
    if (isDuplicate) {
      warnings.add("Caution: Medicine already active. (यह दवा पहले से ही मौजूद है)");
    }

    final medData = MedicalData.medicines[name];
    if (medData != null) {
      final expectedIndication = medData['indication'];
      if (!patientDisease.toLowerCase().contains(expectedIndication.toLowerCase())) {
        warnings.add("Warning: Usually for $expectedIndication. (यह दवा आमतौर पर $expectedIndication के लिए है)");
      }
    }

    if (activeMeds.length >= 5) {
      warnings.add("Notice: 5+ medicines active. (मरीज 5 से ज्यादा दवाइयां ले रहा है)");
    }

    return warnings;
  }

  Future<String?> getAIExplanation(String medicineName) async {
    // Fall back to local data if available
    final local = MedicalData.medicines[medicineName]?['hindi'] as String?;
    try {
      final callable = FirebaseFunctions.instance.httpsCallable('getMedicineExplanation');
      final result = await callable.call({'medicineName': medicineName});
      return result.data as String?;
    } catch (_) {
      return local;
    }
  }
}
