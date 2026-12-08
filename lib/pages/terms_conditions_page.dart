
import 'package:flutter/material.dart';
import '../widgets/legal_page_layout.dart';

class TermsConditionsPage extends StatelessWidget {
  const TermsConditionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const LegalPageLayout(
      title: 'Terms & Conditions',
      subtitle:
          'Know your rights and responsibilities.',
      icon: Icons.description_outlined,

      sections: [
        LegalSection(
          title: 'Acceptance of Terms',
          content:
              'By creating an account and using OlahRasa, '
              'you agree to these Terms and Conditions. '
              'Please read these terms carefully before '
              'using the application.',
        ),

        LegalSection(
          title: 'About OlahRasa',
          content:
              'OlahRasa is an educational application '
              'designed to help users discover recipes, '
              'manage food inventory, track cooking '
              'activities, and monitor nutrition goals.',
        ),

        LegalSection(
          title: 'User Account',
          content:
              'Users are responsible for providing '
              'accurate registration information and '
              'maintaining the confidentiality of their '
              'account credentials. Users must not access '
              'another account without authorization.',
        ),

        LegalSection(
          title: 'Nutrition Information',
          content:
              'Nutrition information, recipe suggestions, '
              'and nutrition targets are provided for '
              'general informational purposes only. '
              'They are not a substitute for professional '
              'medical or nutritional advice. Actual '
              'nutritional values may vary depending '
              'on ingredients and preparation methods.',
        ),

        LegalSection(
          title: 'Recipes and User Content',
          content:
              'Users are responsible for the recipes '
              'and other content they submit. Users must '
              'not upload misleading, harmful, unlawful, '
              'or unauthorized copyrighted content. '
              'Third-party recipe content may be subject '
              'to its respective provider terms.',
        ),

        LegalSection(
          title: 'Tracker and Achievements',
          content:
              'Cooking history, streaks, nutrition '
              'progress, and achievements are calculated '
              'based on recorded user activities. '
              'These features are intended to encourage '
              'healthy habits and do not guarantee '
              'specific health outcomes.',
        ),

        LegalSection(
          title: 'Acceptable Use',
          content:
              'Users must not misuse the application, '
              'manipulate application data, attempt '
              'unauthorized access, or interfere with '
              'the operation of OlahRasa.',
        ),

        LegalSection(
          title: 'Application Availability',
          content:
              'OlahRasa is developed as an academic '
              'project. Features may be updated, '
              'modified, or temporarily unavailable '
              'during development and maintenance.',
        ),

        LegalSection(
          title: 'Changes to These Terms',
          content:
              'These Terms and Conditions may be '
              'updated as the application develops. '
              'Users should review the latest version '
              'and will be informed of material changes '
              'where appropriate.',
        ),
      ],
    );
  }
}
