import 'package:flutter/material.dart';
import '../models/patient.dart';
import '../models/medicine.dart';
import '../services/database_service.dart';
import '../widgets/medicine_card.dart';
import 'add_medicine_screen.dart';
import 'knowledge_hub_screen.dart';
import 'report_upload_screen.dart';

class PatientDetailScreen extends StatelessWidget {
  final Patient patient;

  const PatientDetailScreen({super.key, required this.patient});

  @override
  Widget build(BuildContext context) {
    if (patient.id == null) return const Scaffold(body: Center(child: Text("Invalid Patient")));
    
    final dbService = DatabaseService();

    return Scaffold(
      appBar: AppBar(
        title: Text(patient.name),
      ),
      body: Column(
        children: [
          _buildPatientHeader(patient, context),
          const Divider(),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              children: [
                Icon(Icons.medication, color: Color(0xFF009688)),
                SizedBox(width: 8),
                Text(
                  "Active Medicines",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Medicine>>(
              stream: dbService.getMedicinesStream(patient.id!),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final medicines = snapshot.data ?? [];

                if (medicines.isEmpty) {
                  return const Center(
                    child: Text("No active medicines found for this patient."),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: medicines.length,
                  itemBuilder: (context, index) {
                    return MedicineCard(
                      patient: patient,
                      medicine: medicines[index],
                      showLogActions: false, // Don't show Taken/Missed here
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
            MaterialPageRoute(
              builder: (context) => AddMedicineScreen(patient: patient),
            ),
          );
        },
        label: const Text("Add Medicine"),
        icon: const Icon(Icons.add),
        backgroundColor: const Color(0xFF009688),
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildPatientHeader(Patient patient, BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: const Color(0xFF009688).withOpacity(0.05),
      child: Column(
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 30,
                backgroundColor: Color(0xFF009688),
                child: Icon(Icons.person, color: Colors.white, size: 30),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Age: ${patient.age}", style: const TextStyle(fontSize: 16)),
                  Text("Condition: ${patient.disease}", style: const TextStyle(fontSize: 16)),
                  Text("Caretaker: ${patient.caretaker}", style: const TextStyle(fontSize: 14, color: Colors.grey)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => KnowledgeHubScreen(disease: patient.disease),
                      ),
                    );
                  },
                  icon: const Icon(Icons.lightbulb),
                  label: const Text("AI Knowledge"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ReportUploadScreen(patientId: patient.id!),
                      ),
                    );
                  },
                  icon: const Icon(Icons.upload_file),
                  label: const Text("Reports"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
