import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Policy')),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: _PolicyContent(),
      ),
    );
  }
}

class _PolicyContent extends StatelessWidget {
  const _PolicyContent();

  @override
  Widget build(BuildContext context) {
    const headingStyle = TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF009688));
    const bodyStyle = TextStyle(fontSize: 14, height: 1.6, color: Colors.black87);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Privacy Policy', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text('Last updated: June 2025', style: TextStyle(fontSize: 13, color: Colors.grey[600])),
        const SizedBox(height: 20),
        const Text(
          'Project NEHA ("the App") is a medicine management tool for patient caretakers. '
          'This policy explains what data we collect and how we use it.',
          style: bodyStyle,
        ),
        const SizedBox(height: 20),
        const Text('1. Data We Collect', style: headingStyle),
        const SizedBox(height: 8),
        const Text(
          '• Phone number — used only for authentication via OTP (Firebase Auth).\n'
          '• Patient names and medicine schedules — stored in your private Firebase account.\n'
          '• Medical report images — uploaded by you for AI analysis, stored in Firebase Storage under your account.\n'
          '• Device information — collected automatically by Firebase for crash reporting.',
          style: bodyStyle,
        ),
        const SizedBox(height: 20),
        const Text('2. How We Use Your Data', style: headingStyle),
        const SizedBox(height: 8),
        const Text(
          '• Patient and medicine data is used solely to provide the features of the App.\n'
          '• Medical report text is sent to our secure server to generate AI summaries (via OpenAI). '
          'We do not store this text beyond the duration of the API call.\n'
          '• We do not sell or share your data with third parties for advertising.',
          style: bodyStyle,
        ),
        const SizedBox(height: 20),
        const Text('3. Data Storage and Security', style: headingStyle),
        const SizedBox(height: 8),
        const Text(
          '• All data is stored in Google Firebase, protected by Firebase Security Rules.\n'
          '• Only you (the authenticated user) can access your data.\n'
          '• Data is encrypted in transit using HTTPS.',
          style: bodyStyle,
        ),
        const SizedBox(height: 20),
        const Text('4. Third-Party Services', style: headingStyle),
        const SizedBox(height: 8),
        const Text(
          '• Firebase (Google) — authentication, database, and storage.\n'
          '• OpenAI — medical report analysis (data is processed but not retained).\n'
          'Each service has its own privacy policy.',
          style: bodyStyle,
        ),
        const SizedBox(height: 20),
        const Text('5. Children\'s Privacy', style: headingStyle),
        const SizedBox(height: 8),
        const Text(
          'The App is not directed at children under 13. We do not knowingly collect data from children.',
          style: bodyStyle,
        ),
        const SizedBox(height: 20),
        const Text('6. Your Rights', style: headingStyle),
        const SizedBox(height: 8),
        const Text(
          'You may delete your account and all associated data at any time from within the App settings. '
          'For questions or data requests, contact us at: rupesh2510@gmail.com',
          style: bodyStyle,
        ),
        const SizedBox(height: 20),
        const Text('7. Changes to This Policy', style: headingStyle),
        const SizedBox(height: 8),
        const Text(
          'We may update this policy occasionally. Continued use of the App after changes '
          'constitutes acceptance of the revised policy.',
          style: bodyStyle,
        ),
        const SizedBox(height: 32),
        Text(
          'By using the App you agree to this Privacy Policy.',
          style: TextStyle(fontSize: 13, color: Colors.grey[600], fontStyle: FontStyle.italic),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
