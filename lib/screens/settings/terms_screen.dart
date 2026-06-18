import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';

enum LegalDocType { terms, privacy }

class TermsScreen extends StatelessWidget {
  final LegalDocType type;
  const TermsScreen({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    final isTerms = type == LegalDocType.terms;
    return Scaffold(
      appBar: AppBar(
        title: Text(isTerms ? 'Terms & Conditions' : 'Privacy Policy'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: isTerms ? _termsContent(context) : _privacyContent(context),
      ),
    );
  }

  List<Widget> _termsContent(BuildContext context) => [
        _lastUpdated(context, '20 May 2025'),
        _section(
          context,
          '1. Acceptance of Terms',
          'By accessing or using LegalDiary ("the App"), you agree to be bound by these Terms and Conditions. '
              'If you do not agree to these terms, please do not use the App. '
              'These terms apply to all users of the App, including legal professionals and their staff.',
        ),
        _section(
          context,
          '2. Description of Service',
          'LegalDiary is a practice management application designed exclusively for licensed legal professionals. '
              'It enables users to manage client information, case records, court hearing schedules, and related documents. '
              'The App is intended for professional use only and must not be used for any unlawful purpose.',
        ),
        _section(
          context,
          '3. User Responsibilities',
          'You are solely responsible for:\n'
              '• Maintaining the confidentiality of your login credentials.\n'
              '• All activities that occur under your account.\n'
              '• Ensuring that client data entered into the App is accurate and handled in compliance with applicable professional conduct rules and data protection laws.\n'
              '• Not sharing your account with unauthorised persons.\n'
              '• Promptly notifying us of any unauthorised use of your account.',
        ),
        _section(
          context,
          '4. Client Data & Confidentiality',
          'You acknowledge that client data stored in LegalDiary is subject to attorney-client privilege and professional secrecy obligations. '
              'You must comply with all applicable bar council regulations, data protection legislation, and ethical obligations when storing, processing, or sharing client information through the App. '
              'We do not access, sell, or disclose your client data to third parties except as required by law.',
        ),
        _section(
          context,
          '5. Intellectual Property',
          'All content, features, and functionality within LegalDiary — including but not limited to text, graphics, logos, and software — are the exclusive property of LegalDiary and its licensors. '
              'You may not reproduce, distribute, modify, or create derivative works without express written permission.',
        ),
        _section(
          context,
          '6. Limitation of Liability',
          'To the maximum extent permitted by law, LegalDiary shall not be liable for any indirect, incidental, special, or consequential damages arising from your use of or inability to use the App, including but not limited to loss of data, loss of profits, or business interruption. '
              'The App is provided "as is" without warranties of any kind, either express or implied.',
        ),
        _section(
          context,
          '7. Data Backup & Loss',
          'While we take reasonable measures to safeguard your data through Firebase Cloud infrastructure, you are responsible for maintaining independent backups of critical case and client information. '
              'We are not liable for data loss due to connectivity issues, account deletion, or third-party service outages.',
        ),
        _section(
          context,
          '8. Termination',
          'We reserve the right to suspend or terminate your access to the App at any time for conduct that we believe violates these Terms or is harmful to other users, us, or third parties. '
              'You may terminate your account at any time through the Settings screen.',
        ),
        _section(
          context,
          '9. Changes to Terms',
          'We may revise these Terms at any time. When we do, we will update the "Last Updated" date at the top of this document. '
              'Continued use of the App after changes constitutes acceptance of the revised Terms.',
        ),
        _section(
          context,
          '10. Governing Law',
          'These Terms shall be governed by and construed in accordance with the laws of India. '
              'Any disputes arising under these Terms shall be subject to the exclusive jurisdiction of the courts in New Delhi, India.',
        ),
        _section(
          context,
          '11. Contact',
          'For questions about these Terms, please contact us at:\n'
              'support@legaldiary.app',
        ),
        const SizedBox(height: 32),
      ];

  List<Widget> _privacyContent(BuildContext context) => [
        _lastUpdated(context, '20 May 2025'),
        _section(
          context,
          '1. Information We Collect',
          'We collect information you provide when creating an account and using the App:\n'
              '• Account information: name, email address, and password.\n'
              '• Professional information: firm name, location, bar council number, and specialization.\n'
              '• Case data: client names, case details, hearing schedules, and uploaded documents.\n'
              '• Usage data: app features used and session timestamps (for improving the App).',
        ),
        _section(
          context,
          '2. How We Use Your Information',
          'Your information is used to:\n'
              '• Provide, maintain, and improve the App.\n'
              '• Authenticate your identity and secure your account.\n'
              '• Send push notifications for upcoming hearing reminders (with your permission).\n'
              '• Respond to support requests.\n'
              'We do not use your client data for advertising or sell it to third parties.',
        ),
        _section(
          context,
          '3. Data Storage & Security',
          'Your data is stored securely using Google Firebase (Firestore and Firebase Storage), '
              'which employs industry-standard encryption at rest and in transit. '
              'Profile photos are stored in Firebase Storage under your unique user ID. '
              'We implement access controls ensuring only you can access your data through authenticated requests.',
        ),
        _section(
          context,
          '4. Third-Party Services',
          'LegalDiary uses the following third-party services:\n'
              '• Google Firebase (Authentication, Firestore, Storage) — Data is processed under Google\'s Privacy Policy.\n'
              '• Flutter Local Notifications — operates entirely on-device, no data is transmitted.\n'
              'No third-party analytics or advertising SDKs are included in the App.',
        ),
        _section(
          context,
          '5. Data Retention',
          'Your data is retained for as long as your account is active. '
              'When you delete your account through Settings > Delete Account, your profile and authentication credentials are removed. '
              'Case and client data may be retained for a period to allow recovery in case of accidental deletion.',
        ),
        _section(
          context,
          '6. Your Rights',
          'You have the right to:\n'
              '• Access the personal information we hold about you.\n'
              '• Request correction of inaccurate information via the Edit Profile screen.\n'
              '• Request deletion of your account and associated data.\n'
              '• Withdraw consent at any time by deleting your account.',
        ),
        _section(
          context,
          '7. Children\'s Privacy',
          'LegalDiary is intended for use by licensed legal professionals and is not directed at individuals under 18 years of age. '
              'We do not knowingly collect personal information from minors.',
        ),
        _section(
          context,
          '8. Changes to This Policy',
          'We may update this Privacy Policy periodically. '
              'The "Last Updated" date at the top of this document will reflect the most recent revision. '
              'Your continued use of the App after changes constitutes acceptance of the updated policy.',
        ),
        _section(
          context,
          '9. Contact Us',
          'For privacy-related questions or to exercise your rights, please contact:\n'
              'privacy@legaldiary.app',
        ),
        const SizedBox(height: 32),
      ];

  Widget _lastUpdated(BuildContext context, String date) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Text(
        'Last Updated: $date',
        style: TextStyle(
          fontSize: 12,
          color: isDark ? Colors.white54 : AppTheme.textSecondary,
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }

  Widget _section(BuildContext context, String title, String body) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: isDark ? const Color(0xFF7986CB) : AppTheme.primary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: TextStyle(
              fontSize: 14,
              height: 1.6,
              color: isDark ? Colors.white70 : AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
