import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../routes/app_routes.dart';
import '../../utils/app_colors.dart';
import '../../utils/responsive.dart';

class BookingConfirmationScreen extends StatelessWidget {
  const BookingConfirmationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);
    final String? rideId =
        Get.arguments is String ? Get.arguments as String : null;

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
              Text('Booking Confirmed!',
                  style: TextStyle(
                      fontSize: Responsive.sp(22),
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark)),
              SizedBox(height: Responsive.h(8)),
              Text(
                'Your ride has been successfully booked.',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: Responsive.sp(14), color: AppColors.textGrey),
              ),
              SizedBox(height: Responsive.h(28)),

              Container(
                width: double.infinity,
                padding: EdgeInsets.all(Responsive.w(16)),
                decoration: BoxDecoration(
                  color: AppColors.scaffoldGrey,
                  borderRadius: BorderRadius.circular(Responsive.w(16)),
                ),
                child: Column(
                  children: [
                    _row(
                        'Booking ID',
                        rideId != null
                            ? '#${rideId.substring(0, rideId.length.clamp(0, 8))}'
                            : '—'),
                    _row('Status', 'Confirmed'),
                  ],
                ),
              ),
              SizedBox(height: Responsive.h(32)),

              // Track Live Ride Button
              if (rideId != null) ...[
                SizedBox(
                  width: double.infinity,
                  height: Responsive.h(52),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(Responsive.w(12))),
                    ),
                    onPressed: () =>
                        Get.offNamed(AppRoutes.rideTracking, arguments: rideId),
                    child: Text('Track My Ride',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: Responsive.sp(16),
                            fontWeight: FontWeight.w600)),
                  ),
                ),
                SizedBox(height: Responsive.h(12)),
              ],

              // View History / Bookings Button
              SizedBox(
                width: double.infinity,
                height: Responsive.h(52),
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(Responsive.w(12))),
                  ),
                  onPressed: () => Get.offAllNamed(AppRoutes.rideHistory),
                  child: Text('View My Bookings',
                      style: TextStyle(
                          color: AppColors.primary,
                          fontSize: Responsive.sp(16),
                          fontWeight: FontWeight.w600)),
                ),
              ),
              SizedBox(height: Responsive.h(12)),
              TextButton(
                onPressed: () => Get.offAllNamed(AppRoutes.riderHome),
                child: Text('Back to Home',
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

  Widget _row(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Responsive.h(6)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  color: AppColors.textGrey, fontSize: Responsive.sp(13))),
          Text(value,
              style: TextStyle(
                  fontWeight: FontWeight.w600, fontSize: Responsive.sp(13))),
        ],
      ),
    );
  }
}
