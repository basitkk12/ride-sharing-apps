import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import '../../models/ride_model.dart';
import '../../routes/app_routes.dart';
import '../../services/driver_service.dart';
import '../../services/ride_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/responsive.dart';
import '../../widgets/osm_map_view.dart';

class StartRideScreen extends StatelessWidget {
  StartRideScreen({super.key});

  final RideService _rideService = RideService();
  final DriverService _driverService = DriverService();

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);
    final String rideId = Get.arguments as String;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textDark),
        title: Text('Trip Details', style: TextStyle(color: AppColors.textDark, fontSize: Responsive.sp(17))),
      ),
      body: StreamBuilder<RideModel>(
        stream: _rideService.streamRide(rideId),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final ride = snapshot.data!;
          final pickup = LatLng(ride.pickup.lat, ride.pickup.lng);
          final dropoff = LatLng(ride.dropoff.lat, ride.dropoff.lng);

          return Column(
            children: [
              OsmMapView(
                center: pickup,
                currentLocation: pickup,
                destination: dropoff,
                routePoints: [pickup, dropoff],
                height: Responsive.h(220),
                borderRadius: 0,
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(Responsive.pagePadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(Responsive.w(14)),
                        decoration: BoxDecoration(color: AppColors.scaffoldGrey, borderRadius: BorderRadius.circular(Responsive.w(16))),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(radius: Responsive.w(20), backgroundColor: AppColors.primary.withValues(alpha: 0.1), child: const Icon(Icons.person, color: AppColors.primary)),
                                SizedBox(width: Responsive.w(10)),
                                Text('Passenger', style: TextStyle(fontWeight: FontWeight.w700, fontSize: Responsive.sp(14))),
                              ],
                            ),
                            SizedBox(height: Responsive.h(10)),
                            Text('Pickup', style: TextStyle(color: AppColors.textGrey, fontSize: Responsive.sp(12))),
                            Text(ride.pickup.address, style: TextStyle(fontSize: Responsive.sp(13.5), fontWeight: FontWeight.w600)),
                            SizedBox(height: Responsive.h(8)),
                            Text('Drop-off', style: TextStyle(color: AppColors.textGrey, fontSize: Responsive.sp(12))),
                            Text(ride.dropoff.address, style: TextStyle(fontSize: Responsive.sp(13.5), fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(Responsive.pagePadding),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.danger), padding: EdgeInsets.symmetric(vertical: Responsive.h(14))),
                        onPressed: () async {
                          await _driverService.rejectRequest(rideId); // treat as trip cancel path
                          Get.offAllNamed(AppRoutes.driverDashboard);
                        },
                        child: const Text('Cancel Ride', style: TextStyle(color: AppColors.danger)),
                      ),
                    ),
                    SizedBox(width: Responsive.w(12)),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentOrange, padding: EdgeInsets.symmetric(vertical: Responsive.h(14))),
                        onPressed: () async {
                          await _driverService.startRide(rideId);
                          Get.offNamed(AppRoutes.liveTrackingDriver, arguments: rideId);
                        },
                        child: const Text('Start Ride', style: TextStyle(color: Colors.white)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
