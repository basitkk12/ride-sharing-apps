import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rideshare/screens/ai_chat-screen.dart';
import '../../controllers/location_controller.dart';
import '../../routes/app_routes.dart';
import '../../utils/app_colors.dart';
import '../../utils/responsive.dart';
import '../../widgets/osm_map_view.dart';
import '../../widgets/rider_bottom_nav.dart';

class RiderHomeScreen extends StatelessWidget {
  RiderHomeScreen({super.key});

  final LocationController locationController = Get.put(LocationController());

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);

    return Scaffold(
      backgroundColor: AppColors.white,
      bottomNavigationBar: const RiderBottomNav(currentIndex: 0),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: locationController.refreshLocation,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(
                horizontal: Responsive.pagePadding, vertical: Responsive.h(16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: Responsive.w(24),
                      backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                      child: Icon(Icons.person,
                          color: AppColors.primary, size: Responsive.w(26)),
                    ),
                    SizedBox(width: Responsive.w(12)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Hello, Rider 👋',
                              style: TextStyle(
                                  fontSize: Responsive.sp(18),
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textDark)),
                          SizedBox(height: Responsive.h(2)),
                          Obx(() => Row(
                                children: [
                                  Icon(Icons.location_on,
                                      size: Responsive.w(14),
                                      color: AppColors.primary),
                                  SizedBox(width: Responsive.w(4)),
                                  Expanded(
                                    child: Text(
                                      locationController.permissionDenied.value
                                          ? 'Location permission needed'
                                          : locationController
                                              .currentAddress.value,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                          fontSize: Responsive.sp(12.5),
                                          color: AppColors.textGrey),
                                    ),
                                  ),
                                ],
                              )),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.notifications_none_rounded,
                          color: AppColors.textDark),
                      onPressed: () {},
                    ),
                  ],
                ),
                SizedBox(height: Responsive.h(18)),

                // "Where are you going?" search bar -> goes to Search Ride screen
                GestureDetector(
                  onTap: () => Get.toNamed(AppRoutes.searchRide),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                        horizontal: Responsive.w(16),
                        vertical: Responsive.h(14)),
                    decoration: BoxDecoration(
                      color: AppColors.scaffoldGrey,
                      borderRadius: BorderRadius.circular(Responsive.w(14)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.search,
                            color: AppColors.textGrey, size: Responsive.w(20)),
                        SizedBox(width: Responsive.w(10)),
                        Text('Where are you going?',
                            style: TextStyle(
                                color: AppColors.textGrey,
                                fontSize: Responsive.sp(14))),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: Responsive.h(18)),

                // Live location map preview (free OpenStreetMap — no Google Maps)
                Obx(() {
                  if (locationController.isLoading.value) {
                    return SizedBox(
                      height: Responsive.h(180),
                      child: const Center(child: CircularProgressIndicator()),
                    );
                  }
                  if (locationController.permissionDenied.value ||
                      locationController.currentLatLng.value == null) {
                    return Container(
                      height: Responsive.h(150),
                      decoration: BoxDecoration(
                        color: AppColors.scaffoldGrey,
                        borderRadius: BorderRadius.circular(Responsive.w(16)),
                      ),
                      alignment: Alignment.center,
                      child: TextButton.icon(
                        onPressed: locationController.refreshLocation,
                        icon: const Icon(Icons.my_location),
                        label: const Text('Enable location'),
                      ),
                    );
                  }
                  return OsmMapView(
                    center: locationController.currentLatLng.value!,
                    currentLocation: locationController.currentLatLng.value,
                    height: Responsive.h(180),
                  );
                }),
                SizedBox(height: Responsive.h(20)),

                Text('Quick Actions',
                    style: TextStyle(
                        fontSize: Responsive.sp(16),
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark)),
                SizedBox(height: Responsive.h(12)),
                Row(
                  children: [
                    _QuickAction(
                        icon: Icons.directions_car_filled_rounded,
                        label: 'Find Ride',
                        onTap: () => Get.toNamed(AppRoutes.searchRide)),
                    _QuickAction(
                        icon: Icons.history_rounded,
                        label: 'My Bookings',
                        onTap: () => Get.toNamed(AppRoutes.rideHistory)),
                    _QuickAction(
                        icon: Icons.chat_bubble_outline_rounded,
                        label: 'Chat',
                        onTap: () => Get.toNamed(AppRoutes.riderChatList)),
                    _QuickAction(
                        icon: Icons.support_agent_rounded,
                        label: 'Support',
                        onTap: () {
                          Get.to(() => const AIChatScreen());
                        }),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _QuickAction(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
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
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(Responsive.w(14)),
                ),
                child: Icon(icon,
                    color: AppColors.primary, size: Responsive.w(22)),
              ),
              SizedBox(height: Responsive.h(6)),
              Text(label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: Responsive.sp(11), color: AppColors.textGrey)),
            ],
          ),
        ),
      ),
    );
  }
}
