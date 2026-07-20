import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import '../../utils/app_colors.dart';
import '../../utils/responsive.dart';
import '../../widgets/osm_map_view.dart';

class RideTrackingScreen extends StatelessWidget {
  const RideTrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);

    // Pass rideId as argument: Get.toNamed(AppRoutes.rideTracking, arguments: rideId)
    final String rideId = Get.arguments is String ? Get.arguments : '';

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0.5,
        title: Text('Live Ride Tracking',
            style: TextStyle(
                color: AppColors.textDark, fontSize: Responsive.sp(16))),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
          onPressed: () => Get.back(),
        ),
      ),
      body: SafeArea(
        child: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection('rides')
              .doc(rideId)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (!snapshot.hasData || !snapshot.data!.exists) {
              return const Center(child: Text('Ride details not found.'));
            }

            final data = snapshot.data!.data() as Map<String, dynamic>;

            // Driver Coordinates
            final driverLoc = data['driverLocation'] as Map<String, dynamic>?;
            LatLng? driverLatLng;
            if (driverLoc != null &&
                driverLoc['latitude'] != null &&
                driverLoc['longitude'] != null) {
              driverLatLng = LatLng(
                (driverLoc['latitude'] as num).toDouble(),
                (driverLoc['longitude'] as num).toDouble(),
              );
            }

            // Pickup Coordinates
            final pickupLoc = data['pickup'] as Map<String, dynamic>? ?? {};
            final pickupLatLng = LatLng(
              (pickupLoc['latitude'] as num?)?.toDouble() ?? 24.8607,
              (pickupLoc['longitude'] as num?)?.toDouble() ?? 67.0011,
            );

            final status = data['status']?.toString() ?? 'pending';
            final driverName =
                data['driverName']?.toString() ?? 'Assigned Driver';

            return Column(
              children: [
                // Live OpenStreetMap with Driver Marker
                Expanded(
                  child: OsmMapView(
                    center: driverLatLng ?? pickupLatLng,
                    currentLocation: driverLatLng ?? pickupLatLng,
                    height: double.infinity,
                  ),
                ),

                // Ride Info Card Bottom Sheet
                Container(
                  padding: EdgeInsets.all(Responsive.pagePadding),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 10,
                        offset: const Offset(0, -3),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: Responsive.w(20),
                            backgroundColor:
                                AppColors.primary.withValues(alpha: 0.1),
                            child: const Icon(Icons.person,
                                color: AppColors.primary),
                          ),
                          SizedBox(width: Responsive.w(10)),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(driverName,
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: Responsive.sp(15))),
                                Text('Status: ${status.toUpperCase()}',
                                    style: TextStyle(
                                        color: Colors.green,
                                        fontSize: Responsive.sp(12))),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.chat_bubble_outline,
                                color: AppColors.primary),
                            onPressed: () {
                              Get.toNamed('/chat', arguments: {
                                'rideId': rideId,
                                'peerName': driverName,
                              });
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
