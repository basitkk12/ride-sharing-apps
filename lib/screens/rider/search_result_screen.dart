import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/ride_model.dart';
import '../../routes/app_routes.dart';
import '../../services/ride_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/responsive.dart';

class SearchResultScreen extends StatelessWidget {
  final String from;
  final String to;

  SearchResultScreen({
    super.key,
    required this.from,
    required this.to,
  });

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
        title: Text(
          'Available Rides',
          style: TextStyle(
            color: AppColors.textDark,
            fontSize: Responsive.sp(17),
          ),
        ),
      ),
      body: SafeArea(
        child: StreamBuilder<List<RideModel>>(
          // FIX: Stream works seamlessly with RideService now
          stream: _rideService.streamAvailableRides(from: from, to: to),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final rides = snapshot.data ?? [];

            if (rides.isEmpty) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.all(Responsive.pagePadding),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.search_off_rounded,
                        size: Responsive.w(40),
                        color: AppColors.textGrey,
                      ),
                      SizedBox(height: Responsive.h(12)),
                      Text(
                        from.isEmpty || to.isEmpty
                            ? 'No rides found. Please go back and pick a destination.'
                            : 'No rides found from "$from" to "$to" yet.\nTry a nearby city name or check back soon.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textGrey,
                          fontSize: Responsive.sp(13),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return ListView.separated(
              padding: EdgeInsets.all(Responsive.pagePadding),
              itemCount: rides.length,
              separatorBuilder: (_, __) => SizedBox(height: Responsive.h(12)),
              itemBuilder: (context, index) {
                final ride = rides[index];
                return InkWell(
                  onTap: () {
                    Get.toNamed(AppRoutes.rideDetails, arguments: ride.id);
                  },
                  borderRadius: BorderRadius.circular(Responsive.w(16)),
                  child: Container(
                    padding: EdgeInsets.all(Responsive.w(14)),
                    decoration: BoxDecoration(
                      color: AppColors.scaffoldGrey,
                      borderRadius: BorderRadius.circular(Responsive.w(16)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${ride.pickup.address} → ${ride.dropoff.address}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: Responsive.sp(13.5),
                                ),
                              ),
                              SizedBox(height: Responsive.h(4)),
                              Text(
                                'Available Seats: ${ride.seats}',
                                style: TextStyle(
                                  fontSize: Responsive.sp(12),
                                  color: AppColors.textGrey,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          'Rs. ${ride.fare.toStringAsFixed(0)}',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                            fontSize: Responsive.sp(14),
                          ),
                        ),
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
