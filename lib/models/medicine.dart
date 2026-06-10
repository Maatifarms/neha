import 'package:cloud_firestore/cloud_firestore.dart';

class Medicine {
  final String? id;
  final String name;
  final String dosage;
  final List<String> times; // e.g. ["09:00", "14:00"]
  final DateTime startDate;
  final DateTime endDate;
  final DateTime? createdAt;
  final String createdBy;
  final bool isActive;
  final List<int> notificationIds; // IDs of scheduled local notifications
  final List<String> validationWarnings; // Any safety flags detected

  Medicine({
    this.id,
    required this.name,
    required this.dosage,
    required this.times,
    required this.startDate,
    required this.endDate,
    this.createdAt,
    required this.createdBy,
    this.isActive = true,
    this.notificationIds = const [],
    this.validationWarnings = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'dosage': dosage,
      'times': times,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'createdAt': FieldValue.serverTimestamp(),
      'createdBy': createdBy,
      'isActive': isActive,
      'notificationIds': notificationIds,
      'validationWarnings': validationWarnings,
    };
  }

  // Helper to generate a unique base ID for notifications
  // We use the hash of the document ID or name to get a consistent unique integer
  int get notificationBaseId {
    return (id ?? name).hashCode.abs() % 100000;
  }

  factory Medicine.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Medicine(
      id: doc.id,
      name: data['name'] ?? '',
      dosage: data['dosage'] ?? '',
      times: List<String>.from(data['times'] ?? []),
      startDate: (data['startDate'] as Timestamp).toDate(),
      endDate: (data['endDate'] as Timestamp).toDate(),
      createdAt: data['createdAt'] != null 
          ? (data['createdAt'] as Timestamp).toDate() 
          : null,
      createdBy: data['createdBy'] ?? '',
      isActive: data['isActive'] ?? true,
      notificationIds: List<int>.from(data['notificationIds'] ?? []),
      validationWarnings: List<String>.from(data['validationWarnings'] ?? []),
    );
  }
}
