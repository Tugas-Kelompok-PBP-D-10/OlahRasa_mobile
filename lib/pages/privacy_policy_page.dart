
import 'package:flutter/material.dart';
import '../widgets/legal_page_layout.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const LegalPageLayout(
      title: 'Privacy Policy',
      subtitle:
          'Understand how your information is used.',
      icon: Icons.privacy_tip_outlined,

      sections: [
        LegalSection(
          title: 'Introduction',
          content:
              'This Privacy Policy explains how '
              'OlahRasa collects and uses information '
              'when users access its features and '
              'services.',
        ),

        LegalSection(
          title: 'Information We Collect',
          content:
              'OlahRasa processes information provided '
              'by users and generated through their '
              'activities, which may include:\n\n'
              '• Username and email address.\n'
              '• Account authentication information.\n'
              '• Cooking history and cooking streaks.\n'
              '• Nutrition targets and progress.\n'
              '• Bookmarked recipes and voting activity.\n'
              '• Food inventory information.\n'
              '• Recipes and content submitted by users.',
        ),

        LegalSection(
          title: 'How We Use Your Information',
          content:
              'Information is used to support application '
              'features, including:\n\n'
              '• Creating and managing user accounts.\n'
              '• Authenticating users.\n'
              '• Displaying personalized cooking history.\n'
              '• Calculating nutrition progress.\n'
              '• Managing bookmarks and food inventory.\n'
              '• Tracking achievements and cooking streaks.\n'
              '• Maintaining application functionality.',
        ),

        LegalSection(
          title: 'Authentication and Account Security',
          content:
              'OlahRasa uses account authentication '
              'to identify users and control access '
              'to protected features. Users should '
              'keep their passwords and account '
              'credentials confidential.',
        ),

        LegalSection(
          title: 'Third-Party Services',
          content:
              'OlahRasa may use third-party services '
              'to provide recipe information and '
              'other application functionality. '
              'These services may process information '
              'necessary to provide their features '
              'and may have their own privacy policies.',
        ),

        LegalSection(
          title: 'Data Security',
          content:
              'Access to protected application features '
              'requires authentication. However, no '
              'digital system can guarantee absolute '
              'security. Users should report suspected '
              'security issues to the development team.',
        ),

        LegalSection(
          title: 'User Choices',
          content:
              'Users can manage information through '
              'available application features, including '
              'updating nutrition targets, removing '
              'bookmarks, and managing food inventory. '
              'For other data-related requests, users '
              'may contact the development team.',
        ),

        LegalSection(
          title: 'Data Retention',
          content:
              'Information may be retained as necessary '
              'to support account management and '
              'application functionality. Retention '
              'and deletion procedures should be '
              'confirmed with the development team.',
        ),

        LegalSection(
          title: 'Changes to This Policy',
          content:
              'This Privacy Policy may be updated '
              'as OlahRasa develops new features or '
              'changes its data processing practices. '
              'Users should review the latest version.',
        ),

        LegalSection(
          title: 'Contact Us',
          content:
              'For questions about this Privacy Policy '
              'or the handling of personal information, '
              'please contact the OlahRasa development '
              'team.',
        ),
      ],
    );
  }
}
