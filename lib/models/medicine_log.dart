import 'package:cloud_firestore/cloud_firestore.dart';

class MedicineLog {
  final String? id;
  final String time; // e.g. "09:00"
  final String status; // "taken" / "missed"
  final DateTime timestamp;
  final String userId;
  final String dateKey; // e.g. "2026-04-18"

  MedicineLog({
    this.id,
    required this.time,
    required this.status,
    required this.timestamp,
    required this.userId,
    required this.dateKey,
  });

  Map<String, dynamic> toMap() {
    return {
      'time': time,
      'status': status,
      'timestamp': FieldValue.serverTimestamp(),
      'userId': userId,
      'dateKey': dateKey,
    };
  }

  factory MedicineLog.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return MedicineLog(
      id: doc.id,
      time: data['time'] ?? '',
      status: data['status'] ?? '',
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      userId: data['userId'] ?? '',
      dateKey: data['dateKey'] ?? '',
    );
  }
}
