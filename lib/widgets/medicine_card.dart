import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/patient.dart';
import '../models/medicine.dart';
import 'package:provider/provider.dart';
import '../services/language_provider.dart';
import '../services/tts_service.dart';
import '../services/validation_service.dart';

class MedicineCard extends StatelessWidget {
  final Patient patient;
  final Medicine medicine;
  final bool showLogActions;

  const MedicineCard({
    super.key,
    required this.patient,
    required this.medicine,
    this.showLogActions = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    "💊 ${medicine.name}",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF009688),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.info_outline, color: Colors.blue),
                  onPressed: () => _showAiInfo(context),
                  tooltip: "Medicine Info",
                ),
                IconButton(
                  icon: const Icon(Icons.volume_up, color: Color(0xFF009688)),
                  onPressed: () async {
                    final langProvider = Provider.of<LanguageProvider>(context, listen: false);
                    final locale = langProvider.locale;
                    final String ttsMessage = locale.translate('reminder_body', arguments: {
                      'patient': patient.name,
                      'medicine': medicine.name,
                    });
                    await TtsService().speak(ttsMessage, langProvider.selectedLanguageCode);
                  },
                ),
                if (!medicine.isActive)
                  const Chip(label: Text("Inactive"), backgroundColor: Colors.redAccent),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              "Dosage: ${medicine.dosage}",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const Divider(height: 24),
            Row(
              children: [
                const Icon(Icons.access_time, size: 18, color: Colors.grey),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "⏰ Times: ${medicine.times.join(', ')}",
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.date_range, size: 18, color: Colors.grey),
                const SizedBox(width: 8),
                Text(
                  "🗓️ From ${DateFormat('dd MMM').format(medicine.startDate)} to ${DateFormat('dd MMM yyyy').format(medicine.endDate)}",
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showAiInfo(BuildContext context) async {
    showDialog(
      context: context,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    final explanation = await ValidationService().getAIExplanation(medicine.name);
    
    if (context.mounted) {
      Navigator.pop(context); // Close loading
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text("💊 ${medicine.name}"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(explanation ?? "No information found for this medicine."),
              const SizedBox(height: 16),
              const Text(
                "Disclaimer: यह केवल जानकारी के लिए है। कृपया डॉक्टर से सलाह लें।",
                style: TextStyle(fontSize: 12, color: Colors.red, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("OK")),
          ],
        ),
      );
    }
  }
}
