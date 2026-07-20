import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import '../../models/ride_model.dart';
import '../../routes/app_routes.dart';
import '../../services/driver_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/responsive.dart';

class PassengerDetailsScreen extends StatelessWidget {
  PassengerDetailsScreen({super.key});

  final DriverService _driverService = DriverService();

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);
    final RideModel ride = Get.arguments as RideModel;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textDark),
        title: Text('Passenger Details', style: TextStyle(color: AppColors.textDark, fontSize: Responsive.sp(17))),
      ),
      body: SafeArea(
        child: FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          future: FirebaseFirestore.instance.collection('users').doc(ride.riderId).get(),
          builder: (context, snapshot) {
            final rider = snapshot.data?.data();
            return Padding(
              padding: EdgeInsets.all(Responsive.pagePadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: Responsive.w(32),
                        backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                        child: Icon(Icons.person, color: AppColors.primary, size: Responsive.w(32)),
                      ),
                      SizedBox(width: Responsive.w(14)),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(rider?['fullName'] ?? 'Rider', style: TextStyle(fontWeight: FontWeight.w700, fontSize: Responsive.sp(17))),
                            SizedBox(height: Responsive.h(2)),
                            Text(rider?['phone'] ?? '—', style: TextStyle(color: AppColors.textGrey, fontSize: Responsive.sp(13))),
                          ],
                        ),
                      ),
                      CircleAvatar(
                        backgroundColor: AppColors.success,
                        child: IconButton(
                          icon: const Icon(Icons.call, color: Colors.white, size: 18),
                          onPressed: () {
                            // TODO: url_launcher to dial rider.phone
                          },
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: Responsive.h(24)),
                  _infoRow(Icons.trip_origin, 'Pickup', ride.pickup.address),
                  _infoRow(Icons.location_on_outlined, 'Drop-off', ride.dropoff.address),
                  _infoRow(Icons.event_seat_outlined, 'Seats', '${ride.seats}'),
                  _infoRow(Icons.payments_outlined, 'Fare', 'Rs. ${ride.fare.toStringAsFixed(0)}'),
                  const Spacer(),
                  if (ride.driverId == null)
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.danger), padding: EdgeInsets.symmetric(vertical: Responsive.h(14))),
                            onPressed: () async {
                              await _driverService.rejectRequest(ride.id);
                              Get.back();
                            },
                            child: const Text('Reject', style: TextStyle(color: AppColors.danger)),
                          ),
                        ),
                        SizedBox(width: Responsive.w(12)),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: AppColors.success, padding: EdgeInsets.symmetric(vertical: Responsive.h(14))),
                            onPressed: () async {
                              final user = FirebaseAuth.instance.currentUser;
                              await _driverService.acceptRequest(ride.id, driverName: user?.displayName ?? 'Driver', driverRating: 4.8);
                              Get.offNamed(AppRoutes.acceptReject, arguments: ride);
                            },
                            child: const Text('Accept', style: TextStyle(color: Colors.white)),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Responsive.h(8)),
      child: Row(
        children: [
          Icon(icon, size: Responsive.w(18), color: AppColors.textGrey),
          SizedBox(width: Responsive.w(10)),
          Text('$label: ', style: TextStyle(color: AppColors.textGrey, fontSize: Responsive.sp(13))),
          Expanded(child: Text(value, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w600, fontSize: Responsive.sp(13)))),
        ],
      ),
    );
  }
}
