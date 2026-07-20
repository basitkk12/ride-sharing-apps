import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/ride_model.dart';
import '../../routes/app_routes.dart';
import '../../utils/app_colors.dart';
import '../../utils/responsive.dart';

class AcceptRejectScreen extends StatelessWidget {
  const AcceptRejectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);
    final RideModel? ride =
        Get.arguments is RideModel ? Get.arguments as RideModel : null;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: Responsive.pagePadding),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: Responsive.w(90),
                height: Responsive.w(90),
                decoration: const BoxDecoration(
                    color: AppColors.success, shape: BoxShape.circle),
                child: Icon(Icons.check_rounded,
                    color: Colors.white, size: Responsive.w(48)),
              ),
              SizedBox(height: Responsive.h(24)),
              Text('Request Accepted!',
                  style: TextStyle(
                      fontSize: Responsive.sp(22),
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark)),
              SizedBox(height: Responsive.h(8)),
              Text(
                'The passenger has been added to your ride.',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: Responsive.sp(14), color: AppColors.textGrey),
              ),
              SizedBox(height: Responsive.h(32)),
              SizedBox(
                width: double.infinity,
                height: Responsive.h(52),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accentOrange,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(Responsive.w(12))),
                  ),
                  onPressed: () {
                    if (ride != null) {
                      Get.offNamed(AppRoutes.startRide, arguments: ride.id);
                    } else {
                      Get.offAllNamed(AppRoutes.driverDashboard);
                    }
                  },
                  child: Text('View Details',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: Responsive.sp(16),
                          fontWeight: FontWeight.w600)),
                ),
              ),
              SizedBox(height: Responsive.h(12)),
              TextButton(
                onPressed: () => Get.offAllNamed(AppRoutes.driverDashboard),
                child: Text('Go to My Rides',
                    style: TextStyle(
                        color: AppColors.textGrey,
                        fontSize: Responsive.sp(14))),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
