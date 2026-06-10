import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/patient.dart';
import '../models/medicine.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';
import '../services/validation_service.dart';
import '../services/language_provider.dart';
import 'package:provider/provider.dart';

class AddMedicineScreen extends StatefulWidget {
  final Patient patient;
  const AddMedicineScreen({super.key, required this.patient});

  @override
  State<AddMedicineScreen> createState() => _AddMedicineScreenState();
}

class _AddMedicineScreenState extends State<AddMedicineScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dbService = DatabaseService();
  final _validationService = ValidationService();
  
  bool _isLoading = false;
  bool _isAiLoading = false;
  String? _aiExplanation;

  final _nameController = TextEditingController();
  final _dosageController = TextEditingController();
  
  List<String> _selectedTimes = [];
  List<String> _warnings = [];
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 7));

  @override
  void initState() {
    super.initState();
    _nameController.addListener(_runValidation);
  }

  void _runValidation() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      if (mounted) setState(() => _warnings = []);
      return;
    }

    // Since we don't have a stream of active meds easily here, 
    // we just check basic mismatch/category logic for now
    final warnings = _validationService.validateMedicine(name, widget.patient.disease, []);
    if (mounted) {
      setState(() {
        _warnings = warnings;
        // Reset AI explanation if name changes
        _aiExplanation = null;
      });
    }
  }

  void _askAi() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    setState(() => _isAiLoading = true);
    final explanation = await _validationService.getAIExplanation(name);
    if (mounted) {
      setState(() {
        _aiExplanation = explanation;
        _isAiLoading = false;
      });
    }
  }

  void _addTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );
    if (picked != null) {
      final hour = picked.hour.toString().padLeft(2, '0');
      final minute = picked.minute.toString().padLeft(2, '0');
      final timeString = "$hour:$minute";
      if (!_selectedTimes.contains(timeString)) {
        setState(() => _selectedTimes.add(timeString));
        _selectedTimes.sort();
      }
    }
  }

  void _saveMedicine() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedTimes.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please select at least one time slot")),
        );
        return;
      }

      setState(() => _isLoading = true);
      try {
        final medicine = Medicine(
          name: _nameController.text.trim(),
          dosage: _dosageController.text.trim(),
          times: _selectedTimes,
          startDate: _startDate,
          endDate: _endDate,
          createdBy: FirebaseAuth.instance.currentUser!.uid,
          isActive: true,
          validationWarnings: _warnings,
        );

        final medicineMap = medicine.toMap();
        final medicineId = await _dbService.addMedicine(widget.patient.id!, medicine);
        
        // Create the medicine with its ID for scheduling
        final medicineWithId = Medicine(
          id: medicineId,
          name: medicine.name,
          dosage: medicine.dosage,
          times: medicine.times,
          startDate: medicine.startDate,
          endDate: medicine.endDate,
          createdBy: medicine.createdBy,
          validationWarnings: medicine.validationWarnings,
        );

        // Schedule and get IDs
        final scheduledIds = await NotificationService().scheduleMedicineReminders(widget.patient, medicineWithId);

        // Save scheduled IDs back to Firestore for reliable cancellation
        await _dbService.updateMedicineNotifications(widget.patient.id!, medicineId, scheduledIds);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Medicine added successfully!')),
          );
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
          );
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Add Medicine for ${widget.patient.name}")),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Medicine Name',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.medication),
                          ),
                          validator: (value) => 
                              value == null || value.isEmpty ? 'Required' : null,
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        height: 56,
                        child: OutlinedButton(
                          onPressed: _isAiLoading ? null : _askAi,
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFF009688)),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: _isAiLoading 
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Text("✨ Ask AI", style: TextStyle(fontSize: 12)),
                        ),
                      ),
                    ],
                  ),
                  if (_aiExplanation != null)
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.blue.withOpacity(0.2)),
                      ),
                      child: Text(
                        "ℹ️ AI Answer: $_aiExplanation",
                        style: const TextStyle(fontSize: 14, color: Colors.blue),
                      ),
                    ),
                  if (_warnings.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(top: 16),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.amber.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.amber),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.warning_amber_rounded, color: Colors.orange),
                              SizedBox(width: 8),
                              Text("दवा की जाँच (Safety Check)", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ..._warnings.map((w) => Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text("• $w", style: const TextStyle(fontSize: 13, color: Colors.black87)),
                          )),
                          const Padding(
                            padding: EdgeInsets.only(top: 4.0),
                            child: Text(
                              "यह केवल सुझाव है। कृपया डॉक्टर से अवश्य पूछें।",
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _dosageController,
                    decoration: const InputDecoration(
                      labelText: 'Dosage (e.g. 1 tablet, 5ml)',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.scale),
                    ),
                    validator: (value) => 
                        value == null || value.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 24),
                  const Text("Schedule Times (24h)", style: TextStyle(fontWeight: FontWeight.bold)),
                  Wrap(
                    spacing: 8,
                    children: [
                      ..._selectedTimes.map((time) => Chip(
                        label: Text(time),
                        onDeleted: () => setState(() => _selectedTimes.remove(time)),
                      )),
                      ActionChip(
                        avatar: const Icon(Icons.add),
                        label: const Text("Add Time"),
                        onPressed: _addTime,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Start Date", style: TextStyle(fontWeight: FontWeight.bold)),
                            TextButton.icon(
                              onPressed: () async {
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate: _startDate,
                                  firstDate: DateTime.now().subtract(const Duration(days: 365)),
                                  lastDate: DateTime.now().add(const Duration(days: 365)),
                                );
                                if (picked != null) setState(() => _startDate = picked);
                              },
                              icon: const Icon(Icons.calendar_today),
                              label: Text(DateFormat('dd MMM yyyy').format(_startDate)),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("End Date", style: TextStyle(fontWeight: FontWeight.bold)),
                            TextButton.icon(
                              onPressed: () async {
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate: _endDate,
                                  firstDate: _startDate,
                                  lastDate: DateTime.now().add(const Duration(days: 730)),
                                );
                                if (picked != null) setState(() => _endDate = picked);
                              },
                              icon: const Icon(Icons.calendar_today),
                              label: Text(DateFormat('dd MMM yyyy').format(_endDate)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 48),
                  ElevatedButton(
                    onPressed: _saveMedicine,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF009688),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Save Medicine Schedule', style: TextStyle(fontSize: 18)),
                  ),
                ],
              ),
            ),
          ),
    );
  }
}
