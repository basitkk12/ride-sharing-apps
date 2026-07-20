import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../../utils/app_colors.dart';
import '../../utils/responsive.dart';

class SelectRoleScreen extends StatelessWidget {
  SelectRoleScreen({super.key});

  final AuthController controller = Get.put(AuthController());

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: Responsive.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: Responsive.h(24)),
              Text(
                'I want to join as',
                style: TextStyle(
                  fontSize: Responsive.sp(26),
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              SizedBox(height: Responsive.h(4)),
              Text(
                'Choose your role to get started',
                style: TextStyle(fontSize: Responsive.sp(14), color: AppColors.textGrey),
              ),
              SizedBox(height: Responsive.h(32)),

              Obx(
                () => _RoleCard(
                  title: 'Rider',
                  subtitle: 'Book a ride and save with ease',
                  icon: Icons.directions_car_filled_rounded,
                  color: AppColors.primary,
                  selected: controller.selectedRole.value == 'rider',
                  onTap: () => controller.selectRole('rider'),
                ),
              ),
              SizedBox(height: Responsive.h(16)),
              Obx(
                () => _RoleCard(
                  title: 'Driver',
                  subtitle: 'Offer rides and earn money',
                  icon: Icons.local_taxi_rounded,
                  color: AppColors.accentOrange,
                  selected: controller.selectedRole.value == 'driver',
                  onTap: () => controller.selectRole('driver'),
                ),
              ),

              const Spacer(),

              SizedBox(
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
                    onPressed: controller.isLoading.value
                        ? null
                        : controller.confirmRoleAndContinue,
                    child: controller.isLoading.value
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : Text(
                            'Continue',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: Responsive.sp(16),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
              ),
              SizedBox(height: Responsive.h(24)),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _RoleCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Responsive.w(16)),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        padding: EdgeInsets.all(Responsive.w(18)),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.08) : AppColors.scaffoldGrey,
          borderRadius: BorderRadius.circular(Responsive.w(16)),
          border: Border.all(
            color: selected ? color : AppColors.border,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: Responsive.w(52),
              height: Responsive.w(52),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(Responsive.w(14)),
              ),
              child: Icon(icon, color: color, size: Responsive.w(28)),
            ),
            SizedBox(width: Responsive.w(16)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: Responsive.sp(17),
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  SizedBox(height: Responsive.h(2)),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: Responsive.sp(12.5), color: AppColors.textGrey),
                  ),
                ],
              ),
            ),
            Icon(
              selected ? Icons.check_circle_rounded : Icons.circle_outlined,
              color: selected ? color : AppColors.border,
              size: Responsive.w(24),
            ),
          ],
        ),
      ),
    );
  }
}
