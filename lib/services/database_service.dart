import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../models/patient.dart';
import '../models/medicine.dart';
import '../models/medicine_log.dart';
import '../models/report.dart';
import 'notification_service.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  DatabaseService() {
    // Ensure persistence is enabled for offline-first reliability
    _db.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );
  }

  // Path: apps -> neha -> users -> {userId} -> patients -> {patientId}
  CollectionReference get _patientsRef {
    final user = _auth.currentUser;
    if (user == null) throw Exception("User must be logged in to access data.");
    return _db.collection('apps').doc('neha').collection('users').doc(user.uid).collection('patients');
  }

  // Stream of patients
  Stream<List<Patient>> get patientsStream {
    try {
      return _patientsRef
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map((snapshot) => snapshot.docs
              .map((doc) => Patient.fromFirestore(doc))
              .toList());
    } catch (e) {
      return Stream.value([]);
    }
  }

  // Add a new patient
  Future<void> addPatient(Patient patient) async {
    try {
      await _patientsRef.add(patient.toMap());
    } catch (e) {
      throw Exception("Failed to add patient. Please check your internet connection.");
    }
  }

  // MEDICINE METHODS

  Future<String> addMedicine(String patientId, Medicine medicine) async {
    try {
      final doc = await _patientsRef.doc(patientId).collection('medicines').add(medicine.toMap());
      return doc.id;
    } catch (e) {
      throw Exception("Failed to add medicine: $e");
    }
  }

  Future<void> updateMedicineNotifications(String patientId, String medicineId, List<int> notificationIds) async {
    try {
      await _patientsRef
          .doc(patientId)
          .collection('medicines')
          .doc(medicineId)
          .update({'notificationIds': notificationIds});
    } catch (e) {
      // Background logic failure - don't crash the UI
    }
  }

  Future<void> deleteMedicine(String patientId, Medicine medicine) async {
    try {
      if (medicine.id != null) {
        if (medicine.notificationIds.isNotEmpty) {
          await NotificationService().cancelSpecificReminders(medicine.notificationIds);
        }
        await _patientsRef
            .doc(patientId)
            .collection('medicines')
            .doc(medicine.id)
            .update({'isActive': false, 'notificationIds': []});
      }
    } catch (e) {
      throw Exception("Failed to delete medicine: $e");
    }
  }

  // AUTO-MISSED LOGIC (45 MIN THRESHOLD)
  Future<void> checkAndMarkMissedDoses() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateKey = DateFormat('yyyy-MM-dd').format(now);
    const missedThresholdMinutes = 45;

    try {
      final patientsSnap = await _patientsRef.get();
      for (var patientDoc in patientsSnap.docs) {
        final medicinesSnap = await _patientsRef
            .doc(patientDoc.id)
            .collection('medicines')
            .where('isActive', isEqualTo: true)
            .get();

        for (var medDoc in medicinesSnap.docs) {
          final medicine = Medicine.fromFirestore(medDoc);
          
          if (today.isAfter(medicine.startDate.subtract(const Duration(days: 1))) && 
              today.isBefore(medicine.endDate.add(const Duration(days: 1)))) {
            
            final takenTimes = await getTakenTimesToday(patientDoc.id, medDoc.id, dateKey);

            for (var timeStr in medicine.times) {
              if (takenTimes.contains(timeStr)) continue;

              final parts = timeStr.split(':');
              final schedTime = today.add(Duration(hours: int.parse(parts[0]), minutes: int.parse(parts[1])));
              
              if (now.isAfter(schedTime.add(const Duration(minutes: missedThresholdMinutes)))) {
                await logMedicineStatus(
                  patientDoc.id, 
                  medDoc.id, 
                  MedicineLog(
                    status: 'missed',
                    time: timeStr,
                    dateKey: dateKey,
                    timestamp: now,
                    userId: _auth.currentUser?.uid ?? '',
                  )
                );
              }
            }
          }
        }
      }
    } catch (e) {
      // Silent error for background checker
    }
  }

  Stream<List<Medicine>> getMedicinesStream(String patientId) {
    return _patientsRef
        .doc(patientId)
        .collection('medicines')
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Medicine.fromFirestore(doc))
            .toList());
  }

  Future<void> logMedicineStatus(String patientId, String medicineId, MedicineLog log) async {
    try {
      final logRef = _patientsRef
          .doc(patientId)
          .collection('medicines')
          .doc(medicineId)
          .collection('logs');

      final existing = await logRef
          .where('dateKey', isEqualTo: log.dateKey)
          .where('time', isEqualTo: log.time)
          .get();

      if (existing.docs.isEmpty) {
        await logRef.add(log.toMap());
      }
    } catch (e) {
      throw Exception("Failed to log status. Please try again.");
    }
  }

  Future<List<String>> getTakenTimesToday(String patientId, String medicineId, String dateKey) async {
    try {
      final snapshot = await _patientsRef
          .doc(patientId)
          .collection('medicines')
          .doc(medicineId)
          .collection('logs')
          .where('dateKey', isEqualTo: dateKey)
          .get();
      
      return snapshot.docs.map((doc) => doc['time'] as String).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getTodayMedicinesFlattened() async {
    final List<Map<String, dynamic>> todayModule = [];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateKey = DateFormat('yyyy-MM-dd').format(now);

    try {
      final patientsSnap = await _patientsRef.get();
      
      for (var patientDoc in patientsSnap.docs) {
        final patient = Patient.fromFirestore(patientDoc);
        final medicinesSnap = await _patientsRef
            .doc(patient.id!)
            .collection('medicines')
            .where('isActive', isEqualTo: true)
            .get();

        for (var medDoc in medicinesSnap.docs) {
          final medicine = Medicine.fromFirestore(medDoc);
          
          if (today.isAfter(medicine.startDate.subtract(const Duration(days: 1))) && 
              today.isBefore(medicine.endDate.add(const Duration(days: 1)))) {
            
            final takenTimes = await getTakenTimesToday(patient.id!, medicine.id!, dateKey);

            for (var time in medicine.times) {
              todayModule.add({
                'patient': patient,
                'medicine': medicine,
                'time': time,
                'isLogged': takenTimes.contains(time),
              });
            }
          }
        }
      }

      todayModule.sort((a, b) => (a['time'] as String).compareTo(b['time'] as String));
      return todayModule;
    } catch (e) {
      return [];
    }
  }

  // REPORT METHODS

  Future<void> addReport(String patientId, Report report) async {
    try {
      await _patientsRef.doc(patientId).collection('reports').add(report.toMap());
    } catch (e) {
      throw Exception("Failed to save report.");
    }
  }

  Stream<List<Report>> getReportsStream(String patientId) {
    return _patientsRef
        .doc(patientId)
        .collection('reports')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Report.fromFirestore(doc))
            .toList());
  }
}
