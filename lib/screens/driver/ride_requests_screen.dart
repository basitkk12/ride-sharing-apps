import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import '../../models/ride_model.dart';
import '../../routes/app_routes.dart';
import '../../services/driver_service.dart';
import '../../services/ride_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/responsive.dart';

class RideRequestsScreen extends StatefulWidget {
  const RideRequestsScreen({super.key});

  @override
  State<RideRequestsScreen> createState() => _RideRequestsScreenState();
}

class _RideRequestsScreenState extends State<RideRequestsScreen> {
  final RideService _rideService = RideService();
  final DriverService _driverService = DriverService();
  final List<String> _declinedRideIds = []; // Local declined track

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        title: Text(
          'New Ride Requests',
          style: TextStyle(
            color: AppColors.textDark,
            fontSize: Responsive.sp(17),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: StreamBuilder<List<RideModel>>(
          stream: _rideService.streamNewRequests(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(
                child: Text(
                  'Error loading requests: ${snapshot.error}',
                  style: const TextStyle(color: Colors.red),
                ),
              );
            }

            // Filter out locally declined requests
            final requests = (snapshot.data ?? [])
                .where((ride) => !_declinedRideIds.contains(ride.id))
                .toList();

            if (requests.isEmpty) {
              return Center(
                child: Text(
                  'No pending requests right now.',
                  style: TextStyle(
                    color: AppColors.textGrey,
                    fontSize: Responsive.sp(14),
                  ),
                ),
              );
            }

            return ListView.separated(
              padding: EdgeInsets.all(Responsive.pagePadding),
              itemCount: requests.length,
              separatorBuilder: (_, __) => SizedBox(height: Responsive.h(12)),
              itemBuilder: (context, index) {
                final ride = requests[index];

                // Dynamic Location Extracting (Safe Fallback)
                final pickupText =
                    (ride.pickup != null && ride.pickup.address.isNotEmpty)
                        ? ride.pickup.address
                        : 'Pickup Location';

                final dropoffText =
                    (ride.dropoff != null && ride.dropoff.address.isNotEmpty)
                        ? ride.dropoff.address
                        : 'Drop-off Location';

                return Container(
                  padding: EdgeInsets.all(Responsive.w(14)),
                  decoration: BoxDecoration(
                    color: AppColors.scaffoldGrey,
                    borderRadius: BorderRadius.circular(Responsive.w(16)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: Responsive.w(20),
                            backgroundColor: AppColors.primary.withOpacity(0.1),
                            child: const Icon(Icons.person,
                                color: AppColors.primary),
                          ),
                          SizedBox(width: Responsive.w(10)),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  (ride.driverName != null &&
                                          ride.driverName!.isNotEmpty)
                                      ? ride.driverName!
                                      : 'Passenger Request',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: Responsive.sp(14),
                                  ),
                                ),
                                Text(
                                  '${ride.seats} Seat(s) requested',
                                  style: TextStyle(
                                    color: AppColors.textGrey,
                                    fontSize: Responsive.sp(12),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            'Rs. ${ride.fare?.toStringAsFixed(0) ?? '0'}',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                              fontSize: Responsive.sp(15),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: Responsive.h(10)),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.my_location,
                              size: 16, color: Colors.green),
                          SizedBox(width: Responsive.w(6)),
                          Expanded(
                            child: Text(
                              'From: $pickupText',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: Responsive.sp(13)),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: Responsive.h(4)),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.location_on,
                              size: 16, color: Colors.red),
                          SizedBox(width: Responsive.w(6)),
                          Expanded(
                            child: Text(
                              'To: $dropoffText',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: Responsive.sp(13),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: Responsive.h(14)),
                      Row(
                        children: [
                          // Decline Button
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Colors.red),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(Responsive.w(8)),
                                ),
                              ),
                              onPressed: () async {
                                setState(() {
                                  _declinedRideIds.add(ride.id);
                                });
                                try {
                                  await FirebaseFirestore.instance
                                      .collection('rides')
                                      .doc(ride.id)
                                      .update({'status': 'cancelled'});
                                } catch (_) {}

                                Get.snackbar(
                                  'Declined',
                                  'Ride request declined',
                                  snackPosition: SnackPosition.BOTTOM,
                                );
                              },
                              child: const Text('Decline',
                                  style: TextStyle(color: Colors.red)),
                            ),
                          ),
                          SizedBox(width: Responsive.w(10)),

                          // Accept Button
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(Responsive.w(8)),
                                ),
                              ),
                              onPressed: () async {
                                final user = FirebaseAuth.instance.currentUser;
                                try {
                                  await _driverService.acceptRequest(
                                    ride.id,
                                    driverName: user?.displayName ?? 'Driver',
                                    driverRating: 4.8,
                                  );

                                  // Navigate to Accept/Reject Confirmation Screen
                                  Get.toNamed(
                                    AppRoutes.acceptReject,
                                    arguments: ride,
                                  );
                                } catch (e) {
                                  Get.snackbar(
                                    'Error',
                                    'Failed to accept ride: $e',
                                    snackPosition: SnackPosition.BOTTOM,
                                    backgroundColor: Colors.red.shade100,
                                  );
                                }
                              },
                              child: const Text('Accept',
                                  style: TextStyle(color: Colors.white)),
                            ),
                          ),
                        ],
                      ),
                    ],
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
