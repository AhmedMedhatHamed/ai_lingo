import 'package:ai_lingo/core/utils/app_colors.dart';
import 'package:ai_lingo/core/utils/app_styles.dart';
import 'package:flutter/material.dart';

/// Support email shown on the Help & Support screen. Change it here.
const String supportEmail = 'support.ailingo@gmail.com';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  static const List<({String question, String answer})> _faqs = [
    (
    question: 'How do I practice English?',
    answer:
    'Open the Home tab, pick a scenario (for example ordering coffee) '
        'or start free practice, and chat with the AI tutor in English.',
    ),
    (
    question: 'How does my level change?',
    answer:
    'Your level goes up automatically when your progress reaches 100%. '
        'It moves from Beginner to Intermediate, then to Advanced.',
    ),
    (
    question: 'What is a streak?',
    answer:
    'Your streak counts the days in a row that you practice. '
        'If you miss a full day, the streak starts again from zero.',
    ),
    (
    question: 'How do I save a word or hear it?',
    answer:
    'Open the Vocabulary tab. Tap the bookmark on a word to save it, '
        'and tap the speaker icon to hear how it is pronounced.',
    ),
    (
    question: 'How do I change my password or delete my account?',
    answer:
    'Go to the Profile tab and open Settings. Choose Change Password '
        'or Delete Account. If you forgot your password, tap Forgot '
        'Password on the sign-in screen.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          const SliverAppBar(automaticallyImplyLeading: true),
          SliverToBoxAdapter(
            child: Center(
              child: Text(
                'Help & Support',
                style: AppStyles.almarai400Size24.copyWith(
                  fontSize: 32.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24.0)),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                for (final faq in _faqs)
                  ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    childrenPadding: const EdgeInsets.only(bottom: 12.0),
                    expandedCrossAxisAlignment: CrossAxisAlignment.start,
                    title: Text(
                      faq.question,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.splashColor,
                      ),
                    ),
                    children: [Text(faq.answer)],
                  ),
                const SizedBox(height: 24.0),
                const Text(
                  'Contact us',
                  style: TextStyle(
                    fontSize: 18.0,
                    fontWeight: FontWeight.bold,
                    color: AppColors.splashColor,
                  ),
                ),
                const SizedBox(height: 8.0),
                const Text('Still need help? Send us an email at:'),
                const SizedBox(height: 4.0),
                const SelectableText(
                  supportEmail,
                  style: TextStyle(
                    color: AppColors.primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 32.0),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}
