import 'package:ai_lingo/core/routing/app_routes.dart';
import 'package:ai_lingo/core/utils/app_colors.dart';
import 'package:ai_lingo/core/utils/app_strings.dart';
import 'package:ai_lingo/core/utils/app_styles.dart';
import 'package:ai_lingo/core/widgets/custom_button.dart';
import 'package:ai_lingo/feature/onboarding/model/onboarding_model.dart';
import 'package:dots_indicator/dots_indicator.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PageViewWidget extends StatefulWidget {
  const PageViewWidget({super.key});

  @override
  State<PageViewWidget> createState() => _PageViewWidgetState();
}

class _PageViewWidgetState extends State<PageViewWidget> {
  final PageController controller = PageController();
  int currentIndex = 0;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> _onButtonPressed() async {
    if (currentIndex < onboardingList.length - 1) {
      controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      return;
    }

    // آخر صفحة: احفظ إن الـ onboarding اتشاف وروح للوجين
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('seenOnboarding', true);

    if (!mounted) return;
    Navigator.pushReplacementNamed(context, AppRoutes.loginScreen);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: PageView.builder(
            itemCount: onboardingList.length,
            controller: controller,
            physics: const BouncingScrollPhysics(),
            onPageChanged: (index) {
              setState(() {
                currentIndex = index;
              });
            },
            itemBuilder: (context, index) {
              return Column(
                children: [
                  Text(
                    onboardingList[index].title,
                    style: AppStyles.cairo700Size36,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 30.0),
                  Text(
                    onboardingList[index].description,
                    style: AppStyles.almarai400Size24,
                    textAlign: TextAlign.start,
                  ),
                ],
              );
            },
          ),
        ),
        DotsIndicator(
          dotsCount: onboardingList.length,
          position: currentIndex.toDouble(),
          decorator: DotsDecorator(
            activeColor: AppColors.secondaryColor,
            activeSize: const Size(10, 10),
            spacing: const EdgeInsets.symmetric(horizontal: 5),
          ),
        ),
        const SizedBox(height: 30.0),
        CustomButton(
          text: currentIndex == onboardingList.length - 1
              ? AppStrings.getStarted
              : AppStrings.next,
          onPressed: _onButtonPressed,
        ),
        const SizedBox(height: 30.0),
      ],
    );
  }
}