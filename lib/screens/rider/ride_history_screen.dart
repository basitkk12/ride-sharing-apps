import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../models/ride_model.dart';
import '../../routes/app_routes.dart';
import '../../services/ride_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/responsive.dart';
import '../../widgets/rider_bottom_nav.dart';

class RideHistoryScreen extends StatelessWidget {
  RideHistoryScreen({super.key});

  final RideService _rideService = RideService();

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: AppColors.white,
        bottomNavigationBar: const RiderBottomNav(currentIndex: 1),
        appBar: AppBar(
          backgroundColor: AppColors.white,
          elevation: 0,
          iconTheme: const IconThemeData(color: AppColors.textDark),
          title: Text(
            'Ride History',
            style: TextStyle(
              color: AppColors.textDark,
              fontSize: Responsive.sp(17),
            ),
          ),
          bottom: const TabBar(
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textGrey,
            indicatorColor: AppColors.primary,
            tabs: [
              Tab(text: 'All'),
              Tab(text: 'Completed'),
              Tab(text: 'Cancelled'),
            ],
          ),
        ),
        body: StreamBuilder<List<RideModel>>(
          // FIXED: Changed from streamNewRequests() to streamRideHistory()
          stream: _rideService.streamRideHistory(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return _errorState(context, snapshot.error);
            }
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final rides = snapshot.data ?? [];
            return TabBarView(
              children: [
                _rideList(rides),
                _rideList(
                  rides
                      .where(
                        (r) => r.status.toString().toLowerCase().contains(
                              'completed',
                            ),
                      )
                      .toList(),
                ),
                _rideList(
                  rides
                      .where(
                        (r) => r.status.toString().toLowerCase().contains(
                              'cancelled',
                            ),
                      )
                      .toList(),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _errorState(BuildContext context, Object? error) {
    final message = error.toString();
    final isIndexError =
        message.contains('failed-precondition') || message.contains('index');

    return Padding(
      padding: EdgeInsets.all(Responsive.pagePadding),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline_rounded,
              color: AppColors.danger,
              size: Responsive.w(40),
            ),
            SizedBox(height: Responsive.h(12)),
            Text(
              isIndexError
                  ? 'Firestore needs an index for this query.\nOpen the debug console and tap the link\nFirestore prints, or create it in\nFirebase Console → Firestore → Indexes.'
                  : 'Could not load ride history.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textGrey,
                fontSize: Responsive.sp(13),
              ),
            ),
            SizedBox(height: Responsive.h(6)),
            Text(
              message,
              textAlign: TextAlign.center,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.danger,
                fontSize: Responsive.sp(11),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _rideList(List<RideModel> rides) {
    if (rides.isEmpty) {
      return Center(
        child: Text(
          'No rides found.',
          style: TextStyle(
            color: AppColors.textGrey,
            fontSize: Responsive.sp(14),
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
            if (ride.status.toString().toLowerCase().contains('completed')) {
              Get.toNamed(AppRoutes.rateDriver, arguments: ride.id);
            } else if (ride.status.toString().toLowerCase().contains(
                      'accepted',
                    ) ||
                ride.status.toString().toLowerCase().contains('ongoing')) {
              Get.toNamed(AppRoutes.rideTracking, arguments: ride.id);
            }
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
                        ride.rideDate != null
                            ? DateFormat('MMM d, yyyy').format(ride.rideDate!)
                            : 'Date N/A',
                        style: TextStyle(
                          fontSize: Responsive.sp(12),
                          color: AppColors.textGrey,
                        ),
                      ),
                      SizedBox(height: Responsive.h(4)),
                      _statusChip(ride.status.toString()),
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
  }

  Widget _statusChip(String status) {
    Color color = AppColors.primary;
    final statusLower = status.toLowerCase();
    if (statusLower.contains('completed')) {
      color = AppColors.success;
    } else if (statusLower.contains('cancelled')) {
      color = AppColors.danger;
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Responsive.w(8),
        vertical: Responsive.h(2),
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(Responsive.w(6)),
      ),
      child: Text(
        statusLower.replaceAll('ridestatus.', '').toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: Responsive.sp(10.5),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
