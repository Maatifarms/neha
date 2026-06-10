import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/database_service.dart';
import '../services/language_provider.dart';
import '../utils/localization.dart';
import '../models/patient.dart';
import '../models/medicine.dart';
import '../models/medicine_log.dart';

class TodayViewScreen extends StatefulWidget {
  const TodayViewScreen({super.key});

  @override
  State<TodayViewScreen> createState() => _TodayViewScreenState();
}

class _TodayViewScreenState extends State<TodayViewScreen> {
  final DatabaseService _dbService = DatabaseService();
  bool _isLoading = true;
  List<Map<String, dynamic>> _todayMeds = [];

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  Future<void> _refreshData() async {
    setState(() => _isLoading = true);
    await _dbService.checkAndMarkMissedDoses();
    final meds = await _dbService.getTodayMedicinesFlattened();
    if (mounted) {
      setState(() {
        _todayMeds = meds;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final langProvider = Provider.of<LanguageProvider>(context);
    final locale = langProvider.locale;

    // Grouping
    final now = DateTime.now();
    final currentTime = "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";

    final pending = _todayMeds.where((m) => !m['isLogged'] && (m['time'] as String).compareTo(currentTime) < 0).toList();
    final upcoming = _todayMeds.where((m) => !m['isLogged'] && (m['time'] as String).compareTo(currentTime) >= 0).toList();
    final completed = _todayMeds.where((m) => m['isLogged']).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(locale.translate('view_today_medicines')),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _todayMeds.isEmpty
              ? _buildEmptyState(locale)
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (pending.isNotEmpty) ...[
                      _buildHeader(locale.translate('pending'), Colors.red),
                      ...pending.map((m) => _buildMedicineActionCard(m, isUrgent: true)),
                      const SizedBox(height: 24),
                    ],
                    if (upcoming.isNotEmpty) ...[
                      _buildHeader(locale.translate('upcoming'), const Color(0xFF009688)),
                      ...upcoming.map((m) => _buildMedicineActionCard(m)),
                      const SizedBox(height: 24),
                    ],
                    if (completed.isNotEmpty) ...[
                      _buildHeader(locale.translate('completed'), Colors.grey),
                      ...completed.map((m) => _buildMedicineActionCard(m, isCompleted: true)),
                    ],
                  ],
                ),
    );
  }

  Widget _buildHeader(String title, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color, letterSpacing: 1.2),
      ),
    );
  }

  Widget _buildMedicineActionCard(Map<String, dynamic> medData, {bool isUrgent = false, bool isCompleted = false}) {
    final patient = medData['patient'] as Patient;
    final medicine = medData['medicine'] as Medicine;
    final time = medData['time'] as String;
    final langProvider = Provider.of<LanguageProvider>(context, listen: false);
    final locale = langProvider.locale;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: isUrgent ? Border.all(color: Colors.red.withOpacity(0.5), width: 2) : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isUrgent ? Colors.red.withOpacity(0.1) : const Color(0xFF009688).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    time,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isUrgent ? Colors.red : const Color(0xFF009688),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        medicine.name,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        "${locale.translate('for', arguments: {'patient': patient.name})} (${medicine.dosage})",
                        style: const TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (!isCompleted) ...[
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _buildActionButton(
                      label: locale.translate('missed').toUpperCase(),
                      color: Colors.red,
                      onPressed: () => _logAction(patient.id!, medicine.id!, time, 'missed'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildActionButton(
                      label: locale.translate('taken').toUpperCase(),
                      color: const Color(0xFF009688),
                      onPressed: () => _logAction(patient.id!, medicine.id!, time, 'taken'),
                    ),
                  ),
                ],
              ),
            ] else 
              const Padding(
                padding: EdgeInsets.only(top: 12.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Icon(Icons.check_circle, color: Colors.grey),
                    SizedBox(width: 8),
                    Text("DONE", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({required String label, required Color color, required VoidCallback onPressed}) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 0,
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }

  Future<void> _logAction(String patientId, String medicineId, String time, String status) async {
    final now = DateTime.now();
    final dateKey = DateFormat('yyyy-MM-dd').format(now);
    
    try {
      await _dbService.logMedicineStatus(
        patientId, 
        medicineId, 
        MedicineLog(status: status, time: time, dateKey: dateKey, timestamp: now, userId: FirebaseAuth.instance.currentUser?.uid ?? '')
      );
      _refreshData();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
      }
    }
  }

  Widget _buildEmptyState(AppLocalization locale) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_circle_outline, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            locale.translate('no_data'),
            style: const TextStyle(fontSize: 18, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
