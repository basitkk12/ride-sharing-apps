import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/ride_model.dart';
import '../../routes/app_routes.dart';
import '../../services/driver_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/responsive.dart';

class EndRideScreen extends StatelessWidget {
  EndRideScreen({super.key});

  final DriverService _driverService = DriverService();
  final RxBool isCompleting = false.obs;

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);
    final RideModel ride = Get.arguments as RideModel;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textDark),
        title: Text('Trip Summary', style: TextStyle(color: AppColors.textDark, fontSize: Responsive.sp(17))),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(Responsive.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Column(
                  children: [
                    Container(
                      width: Responsive.w(70),
                      height: Responsive.w(70),
                      decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle),
                      child: Icon(Icons.flag_rounded, color: Colors.white, size: Responsive.w(32)),
                    ),
                    SizedBox(height: Responsive.h(12)),
                    Text('Trip Completed!', style: TextStyle(fontSize: Responsive.sp(20), fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
              SizedBox(height: Responsive.h(28)),

              Container(
                width: double.infinity,
                padding: EdgeInsets.all(Responsive.w(16)),
                decoration: BoxDecoration(color: AppColors.scaffoldGrey, borderRadius: BorderRadius.circular(Responsive.w(16))),
                child: Column(
                  children: [
                    _row('Route', '${ride.pickup.address} → ${ride.dropoff.address}'),
                    _row('Total Amount', 'Rs. ${ride.fare.toStringAsFixed(0)}'),
                    _row('Cash Collected', 'Rs. ${ride.fare.toStringAsFixed(0)}'),
                  ],
                ),
              ),
              const Spacer(),

              SizedBox(
                width: double.infinity,
                height: Responsive.h(52),
                child: Obx(
                  () => ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accentOrange,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Responsive.w(12))),
                    ),
                    onPressed: isCompleting.value
                        ? null
                        : () async {
                            isCompleting.value = true;
                            await _driverService.endRide(ride.id, cashCollected: ride.fare);
                            isCompleting.value = false;
                            Get.offAllNamed(AppRoutes.driverDashboard);
                          },
                    child: isCompleting.value
                        ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : Text('Complete', style: TextStyle(color: Colors.white, fontSize: Responsive.sp(16), fontWeight: FontWeight.w600)),
                  ),
                ),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: Responsive.w(100), child: Text(label, style: TextStyle(color: AppColors.textGrey, fontSize: Responsive.sp(13)))),
          Expanded(child: Text(value, style: TextStyle(fontWeight: FontWeight.w600, fontSize: Responsive.sp(13)))),
        ],
      ),
    );
  }
}
