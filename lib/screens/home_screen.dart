import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../services/language_provider.dart';
import '../models/patient.dart';
import '../widgets/patient_card.dart';
import 'add_patient_screen.dart';
import 'today_view_screen.dart';
import 'patient_detail_screen.dart';
import 'battery_optimization_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final DatabaseService _dbService = DatabaseService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Stability Check: Ensure missed doses are marked as soon as the app is opened
    _checkMissedDoses();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Trigger missed dose check whenever user returns to the app
      _checkMissedDoses();
    }
  }

  Future<void> _checkMissedDoses() async {
    try {
      await _dbService.checkAndMarkMissedDoses();
      if (mounted) setState(() {}); // Refresh UI after check
    } catch (e) {
      // Silent error for background checker
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final langProvider = Provider.of<LanguageProvider>(context);
    final locale = langProvider.locale;

    return Scaffold(
      appBar: AppBar(
        title: Text(locale.translate('app_title')),
        actions: [
          IconButton(
            icon: const Icon(Icons.security),
            tooltip: "Reliability Guide",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BatteryOptimizationScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.today),
            tooltip: locale.translate('view_today_medicines'),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TodayViewScreen()),
              );
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.language),
            onSelected: (code) => langProvider.setLanguage(code),
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'en', child: Text("English")),
              const PopupMenuItem(value: 'hi', child: Text("हिन्दी")),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => authService.signOut(),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildHeroSection(context),
          Expanded(
            child: StreamBuilder<List<Patient>>(
              stream: _dbService.patientsStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text(locale.translate('error_occurred')));
                }

                final patients = snapshot.data ?? [];

                if (patients.isEmpty) {
                  return _buildEmptyState(context);
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: patients.length,
                  itemBuilder: (context, index) {
                    final patient = patients[index];
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PatientDetailScreen(patient: patient),
                          ),
                        );
                      },
                      child: PatientCard(patient: patient),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddPatientScreen()),
          );
        },
        label: Text(locale.translate('add_patient')),
        icon: const Icon(Icons.person_add),
        backgroundColor: const Color(0xFF009688),
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildHeroSection(BuildContext context) {
    final locale = Provider.of<LanguageProvider>(context).locale;
    
    return Container(
      padding: const EdgeInsets.all(20),
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF009688).withOpacity(0.1),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FutureBuilder<List<Map<String, dynamic>>>(
            future: _dbService.getTodayMedicinesFlattened(),
            builder: (context, snapshot) {
              if (!snapshot.hasData || snapshot.data!.isEmpty) return const SizedBox.shrink();
              
              final now = DateTime.now();
              final currentTime = "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";
              
              final nextDose = snapshot.data!.firstWhere(
                (item) => (item['time'] as String).compareTo(currentTime) >= 0 && !item['isLogged'],
                orElse: () => {},
              );

              if (nextDose.isEmpty) return const SizedBox.shrink();

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
                ),
                child: Row(
                  children: [
                    const Icon(Icons.alarm, color: Color(0xFF009688), size: 32),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(locale.translate('next_dose'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
                          Text("${nextDose['time']} - ${nextDose['medicine'].name}", 
                               style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          Text(locale.translate('for', arguments: {'patient': nextDose['patient'].name}), 
                               style: const TextStyle(fontSize: 14, color: Color(0xFF009688))),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          Text(
            locale.translate('patient_registry'),
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TodayViewScreen()),
              );
            },
            icon: const Icon(Icons.calendar_today),
            label: Text(locale.translate('view_today_medicines')),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF009688),
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final locale = Provider.of<LanguageProvider>(context).locale;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            locale.translate('no_patients_added'),
            style: const TextStyle(fontSize: 18, color: Colors.grey),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddPatientScreen()),
              );
            },
            icon: const Icon(Icons.add),
            label: Text(locale.translate('add_your_first_patient')),
          ),
        ],
      ),
    );
  }
}
