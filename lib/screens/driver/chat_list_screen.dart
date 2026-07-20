import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/ride_model.dart';
import '../../routes/app_routes.dart';
import '../../services/driver_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/responsive.dart';

/// Same idea as the rider's chat list, but scoped to rides this driver
/// has accepted — tapping one opens the shared ChatScreen for that ride.
class DriverChatListScreen extends StatelessWidget {
  DriverChatListScreen({super.key});

  final DriverService _driverService = DriverService();

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textDark),
        title: Text('Chats', style: TextStyle(color: AppColors.textDark, fontSize: Responsive.sp(17))),
      ),
      body: SafeArea(
        child: StreamBuilder<List<RideModel>>(
          stream: _driverService.streamMyActiveRides(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final rides = snapshot.data ?? [];

            if (rides.isEmpty) {
              return Padding(
                padding: EdgeInsets.all(Responsive.pagePadding),
                child: Center(
                  child: Text(
                    'No active rides yet. Accept a ride request\nto start chatting with a passenger.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textGrey, fontSize: Responsive.sp(14)),
                  ),
                ),
              );
            }

            return ListView.separated(
              padding: EdgeInsets.all(Responsive.pagePadding),
              itemCount: rides.length,
              separatorBuilder: (_, __) => SizedBox(height: Responsive.h(10)),
              itemBuilder: (context, index) {
                final ride = rides[index];
                return InkWell(
                  onTap: () => Get.toNamed(AppRoutes.chat, arguments: ride.id),
                  borderRadius: BorderRadius.circular(Responsive.w(14)),
                  child: Container(
                    padding: EdgeInsets.all(Responsive.w(14)),
                    decoration: BoxDecoration(color: AppColors.scaffoldGrey, borderRadius: BorderRadius.circular(Responsive.w(14))),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: Responsive.w(22),
                          backgroundColor: AppColors.accentOrange.withValues(alpha: 0.1),
                          child: const Icon(Icons.person, color: AppColors.accentOrange),
                        ),
                        SizedBox(width: Responsive.w(12)),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Passenger', style: TextStyle(fontWeight: FontWeight.w700, fontSize: Responsive.sp(14))),
                              SizedBox(height: Responsive.h(2)),
                              Text('${ride.pickup.address} → ${ride.dropoff.address}',
                                  maxLines: 1, overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: Responsive.sp(12), color: AppColors.textGrey)),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded, color: AppColors.border),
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
