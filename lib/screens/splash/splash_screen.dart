import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../routes/app_routes.dart';
import '../../services/firebase_auth_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/responsive.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();

    // After splash delay, decide where to go:
    // - not logged in -> onboarding (first-time flow)
    // - logged in but no role saved yet -> select role
    // - logged in with a saved role -> straight to their home screen
    Future.delayed(const Duration(seconds: 2), () async {
      if (!mounted) return;
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        Get.offNamed(AppRoutes.onboarding);
        return;
      }
      final role = await FirebaseAuthService().fetchUserRole();
      if (!mounted) return;
      if (role == 'rider') {
        Get.offAllNamed(AppRoutes.riderHome);
      } else if (role == 'driver') {
        Get.offAllNamed(AppRoutes.driverDashboard);
      } else {
        Get.offAllNamed(AppRoutes.selectRole);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: Responsive.pagePadding),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: Responsive.w(90),
                    height: Responsive.w(90),
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.location_on_rounded,
                      color: Colors.white,
                      size: Responsive.w(48),
                    ),
                  ),
                  SizedBox(height: Responsive.h(24)),
                  Text(
                    'RideShare',
                    style: TextStyle(
                      fontSize: Responsive.sp(28),
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  SizedBox(height: Responsive.h(8)),
                  Text(
                    'Share Rides, Save More',
                    style: TextStyle(
                      fontSize: Responsive.sp(14),
                      color: AppColors.textGrey,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
