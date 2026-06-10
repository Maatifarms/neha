import 'package:cloud_firestore/cloud_firestore.dart';

class Patient {
  final String? id;
  final String name;
  final int age;
  final String disease;
  final String caretaker;
  final DateTime createdAt;
  final String createdBy;
  final String app;

  Patient({
    this.id,
    required this.name,
    required this.age,
    required this.disease,
    required this.caretaker,
    required this.createdAt,
    required this.createdBy,
    this.app = 'NEHA',
  });

  // Convert a Patient object into a Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'age': age,
      'disease': disease,
      'caretaker': caretaker,
      'createdAt': FieldValue.serverTimestamp(), // Use server timestamp for writes
      'createdBy': createdBy,
      'app': app,
    };
  }

  // Create a Patient object from a Firestore document
  factory Patient.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Patient(
      id: doc.id,
      name: data['name'] ?? '',
      age: data['age'] ?? 0,
      disease: data['disease'] ?? '',
      caretaker: data['caretaker'] ?? '',
      createdAt: data['createdAt'] != null 
          ? (data['createdAt'] as Timestamp).toDate() 
          : DateTime.now(),
      createdBy: data['createdBy'] ?? '',
      app: data['app'] ?? 'NEHA',
    );
  }
}
