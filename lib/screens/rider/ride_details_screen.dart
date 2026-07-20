import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import '../../controllers/location_controller.dart';
import '../../controllers/ride_controller.dart';
import '../../models/place_model.dart';
import '../../routes/app_routes.dart';
import '../../utils/app_colors.dart';
import '../../utils/responsive.dart';
import '../../widgets/osm_map_view.dart';

class RideDetailsScreen extends StatelessWidget {
  RideDetailsScreen({super.key});

  final LocationController locationController = Get.put(LocationController());
  final RideController rideController = Get.find<RideController>();

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);
    final AvailableRide? ride =
        Get.arguments is AvailableRide ? Get.arguments as AvailableRide : null;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textDark),
        title: Text('Ride Details',
            style: TextStyle(
                color: AppColors.textDark, fontSize: Responsive.sp(17))),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Obx(() {
                final override = rideController.pickupOverride.value;
                final start = override != null
                    ? LatLng(override.lat, override.lng)
                    : locationController.currentLatLng.value;
                final dest = rideController.selectedDestination.value;
                if (start == null) {
                  return SizedBox(
                      height: Responsive.h(200),
                      child: const Center(child: CircularProgressIndicator()));
                }
                return OsmMapView(
                  center: start,
                  currentLocation: start,
                  destination: dest != null ? LatLng(dest.lat, dest.lng) : null,
                  routePoints:
                      dest != null ? [start, LatLng(dest.lat, dest.lng)] : null,
                  height: Responsive.h(220),
                  borderRadius: 0,
                );
              }),
              Padding(
                padding: EdgeInsets.all(Responsive.pagePadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: EdgeInsets.all(Responsive.w(14)),
                      decoration: BoxDecoration(
                        color: AppColors.scaffoldGrey,
                        borderRadius: BorderRadius.circular(Responsive.w(16)),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: Responsive.w(28),
                            backgroundColor:
                                AppColors.primary.withValues(alpha: 0.1),
                            child: Icon(Icons.person,
                                color: AppColors.primary,
                                size: Responsive.w(28)),
                          ),
                          SizedBox(width: Responsive.w(14)),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(ride?.driverName ?? 'Ali Khan',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: Responsive.sp(15))),
                                SizedBox(height: Responsive.h(2)),
                                Row(
                                  children: [
                                    Icon(Icons.star_rounded,
                                        size: Responsive.w(15),
                                        color: AppColors.accentYellow),
                                    Text(
                                        ' ${ride?.driverRating.toStringAsFixed(1) ?? '4.8'}',
                                        style: TextStyle(
                                            fontSize: Responsive.sp(13),
                                            color: AppColors.textGrey)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: Responsive.h(20)),
                    Text('Ride Info',
                        style: TextStyle(
                            fontSize: Responsive.sp(15),
                            fontWeight: FontWeight.w700)),
                    SizedBox(height: Responsive.h(10)),
                    Obx(() => _infoRow(
                          Icons.trip_origin,
                          'From',
                          rideController.pickupOverride.value?.displayName ??
                              locationController.currentAddress.value,
                        )),
                    _infoRow(
                        Icons.location_on,
                        'To',
                        rideController.selectedDestination.value?.displayName ??
                            '—'),
                    _infoRow(Icons.event_seat_outlined, 'Seats', '3 Seats'),
                    _infoRow(Icons.payments_outlined, 'Price',
                        'Rs. ${ride?.price.toStringAsFixed(0) ?? '1,200'}'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.all(Responsive.pagePadding),
        child: SizedBox(
          width: double.infinity,
          height: Responsive.h(52),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Responsive.w(12))),
            ),
            onPressed: () => Get.toNamed(AppRoutes.bookRide, arguments: ride),
            child: Text('Book This Ride',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: Responsive.sp(16),
                    fontWeight: FontWeight.w600)),
          ),
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Responsive.h(6)),
      child: Row(
        children: [
          Icon(icon, size: Responsive.w(18), color: AppColors.textGrey),
          SizedBox(width: Responsive.w(10)),
          Text('$label: ',
              style: TextStyle(
                  color: AppColors.textGrey, fontSize: Responsive.sp(13))),
          Expanded(
            child: Text(value,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: Responsive.sp(13),
                    color: AppColors.textDark)),
          ),
        ],
      ),
    );
  }
}
