import 'package:cloud_firestore/cloud_firestore.dart';

class Report {
  final String? id;
  final String patientId;
  final String imageUrl;
  final String extractedText;
  final Map<String, dynamic>? aiAnalysis;
  final DateTime createdAt;

  Report({
    this.id,
    required this.patientId,
    required this.imageUrl,
    required this.extractedText,
    this.aiAnalysis,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'patientId': patientId,
      'imageUrl': imageUrl,
      'extractedText': extractedText,
      'aiAnalysis': aiAnalysis,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory Report.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Report(
      id: doc.id,
      patientId: data['patientId'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      extractedText: data['extractedText'] ?? '',
      aiAnalysis: data['aiAnalysis'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }
}
