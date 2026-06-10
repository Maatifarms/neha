import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import '../services/report_parser_service.dart';
import '../services/ai_service.dart';
import '../services/database_service.dart';
import '../models/report.dart';
import 'report_analysis_screen.dart';

class ReportUploadScreen extends StatefulWidget {
  final String patientId;
  const ReportUploadScreen({super.key, required this.patientId});

  @override
  State<ReportUploadScreen> createState() => _ReportUploadScreenState();
}

class _ReportUploadScreenState extends State<ReportUploadScreen> {
  final _parser = ReportParserService();
  final _ai = AiService();
  File? _image;
  bool _isProcessing = false;

  Future<void> _pickImage(ImageSource source) async {
    final file = await _parser.pickImage(source);
    if (file != null) {
      setState(() => _image = file);
      _processImage(file);
    }
  }

  Future<void> _processImage(File file) async {
    setState(() => _isProcessing = true);
    try {
      // 1. Upload to Firebase Storage
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('reports')
          .child(widget.patientId)
          .child('${DateTime.now().millisecondsSinceEpoch}.jpg');
      
      final uploadTask = await storageRef.putFile(file);
      final imageUrl = await uploadTask.ref.getDownloadURL();

      // 2. OCR
      final text = await _parser.extractText(file);
      
      // 3. AI Analysis
      final prefs = await SharedPreferences.getInstance();
      final lang = prefs.getString('language_code') ?? 'hi';
      final analysis = await _ai.analyzeMedicalReport(text, lang);

      // 4. Save to Firestore
      final report = Report(
        patientId: widget.patientId,
        imageUrl: imageUrl,
        extractedText: text,
        aiAnalysis: analysis,
        createdAt: DateTime.now(),
      );
      
      await DatabaseService().addReport(widget.patientId, report);
      
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ReportAnalysisScreen(
              image: file,
              extractedText: text,
              analysis: analysis,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  void dispose() {
    _parser.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Upload Report")),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.description, size: 80, color: Colors.grey),
              const SizedBox(height: 24),
              const Text(
                "Upload a photo of your medical report\nfor AI analysis",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
              const SizedBox(height: 48),
              if (_isProcessing)
                const Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text("Reading your report... Please wait", style: TextStyle(fontWeight: FontWeight.bold)),
                  ],
                )
              else ...[
                _buildOption(
                  icon: Icons.camera_alt,
                  label: "Take Photo",
                  onTap: () => _pickImage(ImageSource.camera),
                ),
                const SizedBox(height: 16),
                _buildOption(
                  icon: Icons.photo_library,
                  label: "Choose from Gallery",
                  onTap: () => _pickImage(ImageSource.gallery),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOption({required IconData icon, required String label, required VoidCallback onTap}) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}
