import 'package:flutter/material.dart';
import 'dart:io';

class ReportAnalysisScreen extends StatelessWidget {
  final File image;
  final String extractedText;
  final Map<String, dynamic> analysis;

  const ReportAnalysisScreen({
    super.key,
    required this.image,
    required this.extractedText,
    required this.analysis,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("AI Report Analysis")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildImagePreview(),
            const SizedBox(height: 24),
            _buildSummarySection(),
            const SizedBox(height: 16),
            _buildAlertsSection(),
            const SizedBox(height: 16),
            _buildTipsSection(),
            const SizedBox(height: 24),
            _buildDisclaimer(),
            const SizedBox(height: 32),
            _buildExtractedTextAccordion(),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePreview() {
    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        image: DecorationImage(image: FileImage(image), fit: BoxFit.cover),
      ),
    );
  }

  Widget _buildSummarySection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Summary (सारांश)", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF009688))),
            const Divider(),
            Text(analysis['summary'] ?? "No summary available", style: const TextStyle(fontSize: 16, height: 1.5)),
          ],
        ),
      ),
    );
  }

  Widget _buildAlertsSection() {
    final List alerts = analysis['alerts'] ?? [];
    if (alerts.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Important Alerts (महत्वपूर्ण)", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.red)),
        const SizedBox(height: 8),
        ...alerts.map((alert) => Card(
          color: Colors.red[50],
          margin: const EdgeInsets.only(bottom: 8),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Icon(Icons.warning, color: Colors.red[700]),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("${alert['parameter']}: ${alert['value']} (${alert['status']})", 
                           style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text(alert['explanation'] ?? "", style: const TextStyle(fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        )),
      ],
    );
  }

  Widget _buildTipsSection() {
    final List tips = analysis['tips'] ?? [];
    if (tips.isEmpty) return const SizedBox.shrink();

    return Card(
      color: Colors.blue[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.lightbulb, color: Colors.blue),
                SizedBox(width: 8),
                Text("Caretaker Tips", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.blue)),
              ],
            ),
            const Divider(),
            ...tips.map((tip) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text("• $tip", style: const TextStyle(fontSize: 15)),
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildDisclaimer() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Text(
        "Disclaimer: यह केवल जानकारी के लिए है। कृपया डॉक्टर से सलाह लें।",
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 12, color: Colors.red, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildExtractedTextAccordion() {
    return ExpansionTile(
      title: const Text("View Extracted Text", style: TextStyle(fontSize: 14)),
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          color: Colors.grey[100],
          child: Text(extractedText, style: const TextStyle(fontSize: 12, fontFamily: 'monospace')),
        ),
      ],
    );
  }
}
