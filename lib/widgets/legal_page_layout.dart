
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class LegalSection {
  final String title;
  final String content;

  const LegalSection({
    required this.title,
    required this.content,
  });
}

class LegalPageLayout extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<LegalSection> sections;

  const LegalPageLayout({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.sections,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: AppColors.onboardingGreen,
        foregroundColor: Colors.white,
        elevation: 0,
      ),

      body: Column(
        children: [
          // HEADER
          Container(
            width: double.infinity,
            color: AppColors.onboardingGreen,
            padding: const EdgeInsets.fromLTRB(
              24, 12, 24, 32,
            ),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Icon(
                  icon,
                  color: Colors.white,
                  size: 42,
                ),

                const SizedBox(height: 16),

                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),

          // CONTENT
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 720,
                ),
                child: ListView.separated(
                  padding: const EdgeInsets.all(24),

                  itemCount: sections.length + 1,

                  separatorBuilder: (_, _) =>
                      const Divider(height: 32),

                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return const Text(
                        'Last updated: 7 December 2026',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      );
                    }

                    final section = sections[index - 1];

                    return Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${index.toString().padLeft(2, '0')}. '
                          '${section.title}',
                          style: const TextStyle(
                            color: AppColors.onboardingGreen,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),

                        const SizedBox(height: 12),

                        Text(
                          section.content,
                          style: const TextStyle(
                            fontSize: 14,
                            height: 1.7,
                            color: Color(0xFF424242),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),

          // BACK BUTTON
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor:
                        AppColors.onboardingOrange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'BACK',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
