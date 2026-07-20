import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/ride_model.dart';
import '../../routes/app_routes.dart';
import '../../services/ride_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/responsive.dart';

/// Chat is tied to a specific ride, so this screen lists the rider's
/// active/ongoing rides — tapping one opens the existing ChatScreen
/// for that ride's driver.
class RiderChatListScreen extends StatelessWidget {
  RiderChatListScreen({super.key});

  final RideService _rideService = RideService();

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textDark),
        title: Text('Chats',
            style: TextStyle(
                color: AppColors.textDark, fontSize: Responsive.sp(17))),
      ),
      body: SafeArea(
        child: StreamBuilder<List<RideModel>>(
          stream: _rideService.streamNewRequests(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final activeRides = (snapshot.data ?? [])
                .where((r) =>
                    r.status == RideStatus.accepted ||
                    r.status == RideStatus.ongoing)
                .toList();

            if (activeRides.isEmpty) {
              return Padding(
                padding: EdgeInsets.all(Responsive.pagePadding),
                child: Center(
                  child: Text(
                    'No active rides yet. Once a driver accepts your ride,\nyou can chat with them here.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: AppColors.textGrey, fontSize: Responsive.sp(14)),
                  ),
                ),
              );
            }

            return ListView.separated(
              padding: EdgeInsets.all(Responsive.pagePadding),
              itemCount: activeRides.length,
              separatorBuilder: (_, __) => SizedBox(height: Responsive.h(10)),
              itemBuilder: (context, index) {
                final ride = activeRides[index];
                return InkWell(
                  onTap: () => Get.toNamed(AppRoutes.chat, arguments: ride.id),
                  borderRadius: BorderRadius.circular(Responsive.w(14)),
                  child: Container(
                    padding: EdgeInsets.all(Responsive.w(14)),
                    decoration: BoxDecoration(
                        color: AppColors.scaffoldGrey,
                        borderRadius: BorderRadius.circular(Responsive.w(14))),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: Responsive.w(22),
                          backgroundColor:
                              AppColors.primary.withValues(alpha: 0.1),
                          child: const Icon(Icons.person,
                              color: AppColors.primary),
                        ),
                        SizedBox(width: Responsive.w(12)),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(ride.driverName ?? 'Driver',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: Responsive.sp(14))),
                              SizedBox(height: Responsive.h(2)),
                              Text(
                                  '${ride.pickup.address} → ${ride.dropoff.address}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                      fontSize: Responsive.sp(12),
                                      color: AppColors.textGrey)),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded,
                            color: AppColors.border),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
