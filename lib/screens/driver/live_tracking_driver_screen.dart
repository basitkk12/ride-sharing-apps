import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import '../../controllers/location_controller.dart';
import '../../models/ride_model.dart';
import '../../routes/app_routes.dart';
import '../../services/driver_service.dart';
import '../../services/ride_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/responsive.dart';
import '../../widgets/osm_map_view.dart';

class LiveTrackingDriverScreen extends StatefulWidget {
  const LiveTrackingDriverScreen({super.key});

  @override
  State<LiveTrackingDriverScreen> createState() =>
      _LiveTrackingDriverScreenState();
}

class _LiveTrackingDriverScreenState extends State<LiveTrackingDriverScreen> {
  final RideService _rideService = RideService();
  final DriverService _driverService = DriverService();
  final LocationController locationController = Get.put(LocationController());
  StreamSubscription? _broadcastSub;
  late final String rideId;

  @override
  void initState() {
    super.initState();
    rideId = Get.arguments as String;

    // Every time our GPS position changes, push it straight to Firestore.
    // The rider's Ride Tracking screen is already listening on this same
    // ride document, so the marker moves for them in near real-time —
    // no push notifications, sockets, or paid location APIs needed.
    _broadcastSub = locationController.currentLatLng.listen((latLng) {
      if (latLng != null) {
        _driverService.updateLiveLocation(
            rideId, latLng.latitude, latLng.longitude);
      }
    });
  }

  @override
  void dispose() {
    _broadcastSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textDark),
        title: Text('Live Tracking',
            style: TextStyle(
                color: AppColors.textDark, fontSize: Responsive.sp(17))),
      ),
      body: StreamBuilder<RideModel>(
        stream: _rideService.streamRide(rideId),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());
          final ride = snapshot.data!;
          final dropoff = LatLng(ride.dropoff.lat, ride.dropoff.lng);

          return Obx(() {
            final myLoc = locationController.currentLatLng.value;
            if (myLoc == null)
              return const Center(child: CircularProgressIndicator());

            return Column(
              children: [
                Expanded(
                  child: OsmMapView(
                    center: myLoc,
                    driverLocation: myLoc,
                    destination: dropoff,
                    routePoints: [myLoc, dropoff],
                    height: double.infinity,
                    borderRadius: 0,
                    zoom: 14,
                  ),
                ),
                Container(
                  padding: EdgeInsets.all(Responsive.pagePadding),
                  decoration: const BoxDecoration(
                    color: AppColors.white,
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black12,
                          blurRadius: 10,
                          offset: Offset(0, -2))
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: Responsive.w(12),
                            vertical: Responsive.h(8)),
                        decoration: BoxDecoration(
                            color:
                                AppColors.accentOrange.withValues(alpha: 0.1),
                            borderRadius:
                                BorderRadius.circular(Responsive.w(8))),
                        child: Text('On Trip',
                            style: TextStyle(
                                color: AppColors.accentOrange,
                                fontWeight: FontWeight.w600,
                                fontSize: Responsive.sp(13))),
                      ),
                      SizedBox(height: Responsive.h(10)),
                      Text('Drop-off: ${ride.dropoff.address}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: Responsive.sp(13.5),
                              fontWeight: FontWeight.w600)),
                      SizedBox(height: Responsive.h(14)),
                      SizedBox(
                        width: double.infinity,
                        height: Responsive.h(50),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.danger,
                            shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(Responsive.w(12))),
                          ),
                          onPressed: () =>
                              Get.offNamed(AppRoutes.endRide, arguments: ride),
                          child: Text('End Ride',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: Responsive.sp(15),
                                  fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          });
        },
      ),
    );
  }
}
