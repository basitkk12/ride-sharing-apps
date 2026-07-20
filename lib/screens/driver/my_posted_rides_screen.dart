import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../models/posted_ride_model.dart';
import '../../services/driver_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/responsive.dart';
import '../../widgets/driver_bottom_nav.dart';

class MyPostedRidesScreen extends StatelessWidget {
  MyPostedRidesScreen({super.key});

  final DriverService _driverService = DriverService();

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: AppColors.white,
        bottomNavigationBar: const DriverBottomNav(currentIndex: 1),
        appBar: AppBar(
          backgroundColor: AppColors.white,
          elevation: 0,
          iconTheme: const IconThemeData(color: AppColors.textDark),
          title: Text('My Posted Rides', style: TextStyle(color: AppColors.textDark, fontSize: Responsive.sp(17))),
          bottom: const TabBar(
            labelColor: AppColors.accentOrange,
            unselectedLabelColor: AppColors.textGrey,
            indicatorColor: AppColors.accentOrange,
            tabs: [Tab(text: 'Active'), Tab(text: 'Completed'), Tab(text: 'Cancelled')],
          ),
        ),
        body: StreamBuilder<List<PostedRideModel>>(
          stream: _driverService.streamMyPostedRides(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final rides = snapshot.data ?? [];
            return TabBarView(
              children: [
                _list(rides.where((r) => r.status == PostedRideStatus.active).toList(), showCancel: true),
                _list(rides.where((r) => r.status == PostedRideStatus.completed).toList()),
                _list(rides.where((r) => r.status == PostedRideStatus.cancelled).toList()),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _list(List<PostedRideModel> rides, {bool showCancel = false}) {
    if (rides.isEmpty) {
      return Center(child: Text('Nothing here yet.', style: TextStyle(color: AppColors.textGrey, fontSize: Responsive.sp(14))));
    }
    return ListView.separated(
      padding: EdgeInsets.all(Responsive.pagePadding),
      itemCount: rides.length,
      separatorBuilder: (_, __) => SizedBox(height: Responsive.h(12)),
      itemBuilder: (context, index) {
        final ride = rides[index];
        return Container(
          padding: EdgeInsets.all(Responsive.w(14)),
          decoration: BoxDecoration(color: AppColors.scaffoldGrey, borderRadius: BorderRadius.circular(Responsive.w(16))),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('${ride.fromCity} → ${ride.toCity}',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: Responsive.sp(14))),
                  ),
                  Text('Rs. ${ride.pricePerSeat.toStringAsFixed(0)}',
                      style: TextStyle(color: AppColors.accentOrange, fontWeight: FontWeight.w700, fontSize: Responsive.sp(14))),
                ],
              ),
              SizedBox(height: Responsive.h(4)),
              Text(DateFormat('MMM d, yyyy • h:mm a').format(ride.departureTime),
                  style: TextStyle(fontSize: Responsive.sp(12), color: AppColors.textGrey)),
              SizedBox(height: Responsive.h(4)),
              Text('${ride.seatsAvailable}/${ride.seatsTotal} seats available',
                  style: TextStyle(fontSize: Responsive.sp(12), color: AppColors.textGrey)),
              if (showCancel) ...[
                SizedBox(height: Responsive.h(10)),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => _driverService.cancelPostedRide(ride.id),
                    child: const Text('Cancel Ride', style: TextStyle(color: AppColors.danger)),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
