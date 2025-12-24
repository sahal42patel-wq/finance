import 'package:flutter/material.dart';

class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Legal & Compliance')),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: const [
          _LegalSection(
            title: 'Privacy Policy',
            content: '''
Last Updated: 2025-12-21

1. Data Collection
FinTrack collects user-provided data such as names, email addresses, and financial transaction details. All data is stored locally on your device or in your personal secure storage. We do not sell your personal data.

2. Usage
We use your data solely to provide financial tracking and analysis services. AI features process data ephemerally and do not retain it for model training.

3. Contact
For questions, please contact support@fintrack.app.
''',
          ),
          Divider(),
          _LegalSection(
            title: 'Terms of Service',
            content: '''
1. Acceptance
By using FinTrack, you agree to these terms.

2. Disclaimer
FinTrack provides financial insights but does not constitute professional financial advice. Always consult a certified advisor.

3. Termination
We reserve the right to terminate access for violations of these terms.
''',
          ),
        ],
      ),
    );
  }
}

class _LegalSection extends StatelessWidget {
  final String title;
  final String content;

  const _LegalSection({required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(content, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 16),
      ],
    );
  }
}
