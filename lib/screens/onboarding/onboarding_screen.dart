import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../controllers/onboarding_controller.dart';
import '../../routes/app_routes.dart';
import '../../utils/app_colors.dart';
import '../../utils/responsive.dart';

class OnboardingData {
  final IconData icon;
  final String title;
  final String description;
  const OnboardingData({required this.icon, required this.title, required this.description});
}

const List<OnboardingData> _slides = [
  OnboardingData(
    icon: Icons.local_taxi_rounded,
    title: 'Book Rides in Just a Tap',
    description: 'Find nearby rides and book instantly with ease.',
  ),
  OnboardingData(
    icon: Icons.verified_user_rounded,
    title: 'Safe, Reliable and Affordable',
    description: 'Verified drivers, secure rides and best prices.',
  ),
  OnboardingData(
    icon: Icons.groups_rounded,
    title: 'Travel Together, Go Further',
    description: 'Share rides, save money and help the environment.',
  ),
];

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);
    final controller = Get.put(OnboardingController());

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Skip button
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: EdgeInsets.only(right: Responsive.pagePadding, top: Responsive.h(8)),
                child: TextButton(
                  onPressed: () => Get.offNamed(AppRoutes.login),
                  child: Text(
                    'Skip',
                    style: TextStyle(color: AppColors.textGrey, fontSize: Responsive.sp(14)),
                  ),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: controller.pageController,
                onPageChanged: controller.onPageChanged,
                itemCount: _slides.length,
                itemBuilder: (context, index) => _OnboardingSlide(data: _slides[index]),
              ),
            ),
            SizedBox(height: Responsive.h(16)),
            SmoothPageIndicator(
              controller: controller.pageController,
              count: _slides.length,
              effect: WormEffect(
                dotHeight: Responsive.w(8),
                dotWidth: Responsive.w(8),
                activeDotColor: AppColors.primary,
                dotColor: AppColors.border,
              ),
            ),
            SizedBox(height: Responsive.h(24)),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: Responsive.pagePadding),
              child: SizedBox(
                width: double.infinity,
                height: Responsive.h(52),
                child: Obx(
                  () => ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(Responsive.w(12)),
                      ),
                    ),
                    onPressed: () {
                      if (controller.isLastPage) {
                        Get.offNamed(AppRoutes.login);
                      } else {
                        controller.nextPage();
                      }
                    },
                    child: Text(
                      controller.isLastPage ? 'Get Started' : 'Next',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: Responsive.sp(16),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: Responsive.h(24)),
          ],
        ),
      ),
    );
  }
}

class _OnboardingSlide extends StatelessWidget {
  final OnboardingData data;
  const _OnboardingSlide({required this.data});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: Responsive.pagePadding),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: Responsive.w(200),
            height: Responsive.w(200),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(data.icon, size: Responsive.w(90), color: AppColors.primary),
          ),
          SizedBox(height: Responsive.h(40)),
          Text(
            data.title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: Responsive.sp(22),
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
          SizedBox(height: Responsive.h(12)),
          Text(
            data.description,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: Responsive.sp(14), color: AppColors.textGrey),
          ),
        ],
      ),
    );
  }
}
