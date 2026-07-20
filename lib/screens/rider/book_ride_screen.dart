import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/location_controller.dart';
import '../../controllers/ride_controller.dart';
import '../../models/place_model.dart';
import '../../routes/app_routes.dart';
import '../../utils/app_colors.dart';
import '../../utils/responsive.dart';

class BookRideScreen extends StatelessWidget {
  BookRideScreen({super.key});

  final LocationController locationController = Get.find<LocationController>();
  final RideController rideController = Get.find<RideController>();
  final RxInt seats = 1.obs;

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);
    final AvailableRide? ride = Get.arguments is AvailableRide ? Get.arguments as AvailableRide : null;
    final double farePerSeat = ride?.price ?? 1200;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textDark),
        title: Text('Booking Details', style: TextStyle(color: AppColors.textDark, fontSize: Responsive.sp(17))),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(Responsive.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.all(Responsive.w(16)),
                decoration: BoxDecoration(
                  color: AppColors.scaffoldGrey,
                  borderRadius: BorderRadius.circular(Responsive.w(16)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Obx(() => Text(
                          '${rideController.pickupOverride.value?.displayName ?? locationController.currentAddress.value} → ${rideController.selectedDestination.value?.displayName ?? "Destination"}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: Responsive.sp(15)),
                        )),
                    SizedBox(height: Responsive.h(10)),
                    Row(
                      children: [
                        Icon(Icons.event_seat_outlined, size: Responsive.w(18), color: AppColors.textGrey),
                        SizedBox(width: Responsive.w(8)),
                        Text('Seats', style: TextStyle(color: AppColors.textGrey, fontSize: Responsive.sp(13))),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline, color: AppColors.primary),
                          onPressed: () => seats.value = (seats.value > 1) ? seats.value - 1 : 1,
                        ),
                        Obx(() => Text('${seats.value}', style: TextStyle(fontSize: Responsive.sp(15), fontWeight: FontWeight.w700))),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline, color: AppColors.primary),
                          onPressed: () => seats.value = (seats.value < 4) ? seats.value + 1 : 4,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: Responsive.h(20)),

              Text('Fare Summary', style: TextStyle(fontSize: Responsive.sp(15), fontWeight: FontWeight.w700)),
              SizedBox(height: Responsive.h(10)),
              _fareRow('Price per seat', 'Rs. ${farePerSeat.toStringAsFixed(0)}'),
              Obx(() => _fareRow('Seats', '${seats.value}')),
              const Divider(height: 24),
              Obx(() => _fareRow(
                    'Total Amount',
                    'Rs. ${(farePerSeat * seats.value).toStringAsFixed(0)}',
                    bold: true,
                  )),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.all(Responsive.pagePadding),
        child: SizedBox(
          width: double.infinity,
          height: Responsive.h(52),
          child: Obx(
            () => ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Responsive.w(12))),
              ),
              onPressed: rideController.isBooking.value
                  ? null
                  : () async {
                      final override = rideController.pickupOverride.value;
                      final gpsLoc = locationController.currentLatLng.value;
                      if (override == null && gpsLoc == null) return;

                      final pickupLat = override?.lat ?? gpsLoc!.latitude;
                      final pickupLng = override?.lng ?? gpsLoc!.longitude;
                      final pickupAddress = override?.displayName ?? locationController.currentAddress.value;

                      final rideId = await rideController.confirmBooking(
                        pickupLat: pickupLat,
                        pickupLng: pickupLng,
                        pickupAddress: pickupAddress,
                        fare: farePerSeat * seats.value,
                        seats: seats.value,
                      );
                      if (rideId != null) {
                        Get.toNamed(AppRoutes.bookingConfirmation, arguments: rideId);
                      }
                    },
              child: rideController.isBooking.value
                  ? const SizedBox(
                      width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : Text('Confirm Booking',
                      style: TextStyle(color: Colors.white, fontSize: Responsive.sp(16), fontWeight: FontWeight.w600)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _fareRow(String label, String value, {bool bold = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Responsive.h(4)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: AppColors.textGrey, fontSize: Responsive.sp(14))),
          Text(
            value,
            style: TextStyle(
              fontSize: Responsive.sp(bold ? 16 : 14),
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              color: bold ? AppColors.primary : AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}
