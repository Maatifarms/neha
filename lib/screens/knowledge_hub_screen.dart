import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/ai_service.dart';

class KnowledgeHubScreen extends StatefulWidget {
  final String disease;
  const KnowledgeHubScreen({super.key, required this.disease});

  @override
  State<KnowledgeHubScreen> createState() => _KnowledgeHubScreenState();
}

class _KnowledgeHubScreenState extends State<KnowledgeHubScreen> {
  final _aiService = AiService();
  bool _isLoading = true;
  Map<String, dynamic> _data = {};

  @override
  void initState() {
    super.initState();
    _fetchKnowledge();
  }

  Future<void> _fetchKnowledge() async {
    setState(() => _isLoading = true);
    final prefs = await SharedPreferences.getInstance();
    final lang = prefs.getString('language_code') ?? 'hi';
    final data = await _aiService.getDiseaseKnowledge(widget.disease, lang);
    if (mounted) {
      setState(() {
        _data = data;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Knowledge Hub")),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 16),
                  _buildSection("What is it?", _data['whatIsIt']),
                  _buildListSection("Symptoms", _data['symptoms']),
                  _buildListSection("Do's", _data['dos'], color: Colors.green),
                  _buildListSection("Don'ts", _data['donts'], color: Colors.red),
                  _buildSection("Diet Tips", _data['diet'].toString()),
                  const SizedBox(height: 24),
                  _buildDisclaimer(),
                ],
              ),
            ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF009688).withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Icon(Icons.menu_book, size: 48, color: Color(0xFF009688)),
          const SizedBox(height: 12),
          Text(_data['title'] ?? widget.disease, 
               style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildSection(String title, dynamic content) {
    if (content == null) return const SizedBox.shrink();
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF009688))),
            const Divider(),
            Text(content.toString(), style: const TextStyle(fontSize: 16, height: 1.5)),
          ],
        ),
      ),
    );
  }

  Widget _buildListSection(String title, dynamic list, {Color color = Colors.black}) {
    if (list == null || !(list is List)) return const SizedBox.shrink();
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: color)),
            const Divider(),
            ...list.map((item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("• ", style: TextStyle(fontWeight: FontWeight.bold, color: color)),
                  Expanded(child: Text(item.toString(), style: const TextStyle(fontSize: 16))),
                ],
              ),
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
}
