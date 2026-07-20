import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../../controllers/driver_controller.dart';
import '../../models/ride_model.dart';
import '../../routes/app_routes.dart';
import '../../services/driver_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/responsive.dart';
import '../../widgets/driver_bottom_nav.dart';

class DriverDashboardScreen extends StatelessWidget {
  DriverDashboardScreen({super.key});

  final DriverController controller = Get.put(DriverController());
  final DriverService _driverService = DriverService();

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);
    final driverName = FirebaseAuth.instance.currentUser?.displayName ?? 'Driver';

    return Scaffold(
      backgroundColor: AppColors.white,
      bottomNavigationBar: const DriverBottomNav(currentIndex: 0),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: controller.refresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: Responsive.pagePadding, vertical: Responsive.h(16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Orange gradient header — matches the driver-module accent color
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(Responsive.w(18)),
                  decoration: BoxDecoration(
                    color: AppColors.accentOrange,
                    borderRadius: BorderRadius.circular(Responsive.w(18)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text('Hello, $driverName',
                                style: TextStyle(color: Colors.white, fontSize: Responsive.sp(18), fontWeight: FontWeight.w700)),
                          ),
                          Obx(() => Row(
                                children: [
                                  Text(controller.isOnline.value ? 'Online' : 'Offline',
                                      style: TextStyle(color: Colors.white, fontSize: Responsive.sp(12))),
                                  Switch(
                                    value: controller.isOnline.value,
                                    activeThumbColor: Colors.white,
                                    onChanged: controller.toggleOnline,
                                  ),
                                ],
                              )),
                        ],
                      ),
                      Obx(() => Text(
                            controller.isOnline.value ? 'You are online' : 'You are offline',
                            style: TextStyle(color: Colors.white70, fontSize: Responsive.sp(13)),
                          )),
                      SizedBox(height: Responsive.h(16)),
                      Row(
                        children: [
                          Obx(() => _statBlock("Today's Earnings", 'Rs. ${controller.totalEarnings.value.toStringAsFixed(0)}')),
                          Obx(() => _statBlock('Rides', '${controller.completedRides.value}')),
                          _statBlock('Rating', '4.8'),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: Responsive.h(22)),

                Text('Quick Actions', style: TextStyle(fontSize: Responsive.sp(16), fontWeight: FontWeight.w700)),
                SizedBox(height: Responsive.h(12)),
                Row(
                  children: [
                    _quickAction(Icons.add_road_rounded, 'Offer a Ride', () => Get.toNamed(AppRoutes.offerRide)),
                    _quickAction(Icons.list_alt_rounded, 'My Rides', () => Get.toNamed(AppRoutes.myPostedRides)),
                    _quickAction(Icons.notifications_none_rounded, 'Requests', () => Get.toNamed(AppRoutes.rideRequests)),
                    _quickAction(Icons.account_balance_wallet_outlined, 'Earnings', () => Get.toNamed(AppRoutes.earnings)),
                  ],
                ),
                SizedBox(height: Responsive.h(24)),

                Text('Upcoming Ride', style: TextStyle(fontSize: Responsive.sp(16), fontWeight: FontWeight.w700)),
                SizedBox(height: Responsive.h(12)),
                StreamBuilder<List<RideModel>>(
                  stream: _driverService.streamMyActiveRides(),
                  builder: (context, snapshot) {
                    final rides = snapshot.data ?? [];
                    if (rides.isEmpty) {
                      return Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(Responsive.w(16)),
                        decoration: BoxDecoration(color: AppColors.scaffoldGrey, borderRadius: BorderRadius.circular(Responsive.w(14))),
                        child: Text('No upcoming rides. Publish a ride or check requests.',
                            style: TextStyle(color: AppColors.textGrey, fontSize: Responsive.sp(13))),
                      );
                    }
                    final ride = rides.first;
                    return Container(
                      padding: EdgeInsets.all(Responsive.w(16)),
                      decoration: BoxDecoration(color: AppColors.scaffoldGrey, borderRadius: BorderRadius.circular(Responsive.w(16))),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${ride.pickup.address} → ${ride.dropoff.address}',
                              maxLines: 1, overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontWeight: FontWeight.w700, fontSize: Responsive.sp(14))),
                          SizedBox(height: Responsive.h(4)),
                          Text(DateFormat('MMM d, yyyy • h:mm a').format(ride.rideDate),
                              style: TextStyle(color: AppColors.textGrey, fontSize: Responsive.sp(12))),
                          SizedBox(height: Responsive.h(10)),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () => Get.toNamed(AppRoutes.startRide, arguments: ride.id),
                              child: const Text('View Details'),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statBlock(String label, String value) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: TextStyle(color: Colors.white, fontSize: Responsive.sp(16), fontWeight: FontWeight.w700)),
          SizedBox(height: Responsive.h(2)),
          Text(label, textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, fontSize: Responsive.sp(10.5))),
        ],
      ),
    );
  }

  Widget _quickAction(IconData icon, String label, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Responsive.w(14)),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: Responsive.h(8)),
          child: Column(
            children: [
              Container(
                width: Responsive.w(48),
                height: Responsive.w(48),
                decoration: BoxDecoration(color: AppColors.accentOrange.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(Responsive.w(14))),
                child: Icon(icon, color: AppColors.accentOrange, size: Responsive.w(22)),
              ),
              SizedBox(height: Responsive.h(6)),
              Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: Responsive.sp(10.5), color: AppColors.textGrey)),
            ],
          ),
        ),
      ),
    );
  }
}
