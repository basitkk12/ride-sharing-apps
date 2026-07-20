import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../controllers/location_controller.dart';
import '../../controllers/ride_controller.dart';
import '../../routes/app_routes.dart';
import '../../utils/app_colors.dart';
import '../../utils/responsive.dart';
import '../../widgets/osm_map_view.dart';

class SearchRideScreen extends StatefulWidget {
  const SearchRideScreen({super.key});

  @override
  State<SearchRideScreen> createState() => _SearchRideScreenState();
}

class _SearchRideScreenState extends State<SearchRideScreen> {
  final LocationController locationController = Get.put(LocationController());
  final RideController rideController = Get.put(RideController());
  final _fromController = TextEditingController();
  final _toController = TextEditingController();
  bool _isPostingRequest = false;

  // Post Custom Ride Request to Firestore so Driver can see it
  Future<void> _postRideRequest() async {
    if (rideController.selectedDestination.value == null &&
        _toController.text.trim().isEmpty) {
      Get.snackbar(
          'Select Destination', 'Please enter destination before requesting.');
      return;
    }

    setState(() => _isPostingRequest = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      final effectiveFrom = rideController.pickupOverride.value?.displayName ??
          locationController.currentAddress.value;
      final effectiveTo =
          rideController.selectedDestination.value?.displayName ??
              _toController.text.trim();

      await FirebaseFirestore.instance.collection('rides').add({
        'riderId': user?.uid ?? '',
        'riderName': user?.displayName ?? 'Rider',
        'from': effectiveFrom,
        'to': effectiveTo,
        'date': DateFormat('yyyy-MM-dd').format(rideController.rideDate.value),
        'status': 'pending', // 'pending' status so drivers can see and accept
        'type': 'rider_request',
        'createdAt': FieldValue.serverTimestamp(),
        'pickup': {
          'address': effectiveFrom,
          'latitude': rideController.pickupOverride.value?.lat ??
              locationController.currentLatLng.value?.latitude ??
              0.0,
          'longitude': rideController.pickupOverride.value?.lng ??
              locationController.currentLatLng.value?.longitude ??
              0.0,
        },
        'dropoff': {
          'address': effectiveTo,
          'latitude': rideController.selectedDestination.value?.lat ?? 0.0,
          'longitude': rideController.selectedDestination.value?.lng ?? 0.0,
        },
      });

      Get.snackbar('Success', 'Your ride request has been posted for drivers!');
    } catch (e) {
      Get.snackbar('Error', 'Failed to post request: $e');
    } finally {
      setState(() => _isPostingRequest = false);
    }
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
        title: Text('Search Ride',
            style: TextStyle(
                color: AppColors.textDark, fontSize: Responsive.sp(17))),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Obx(() {
              final pickupOverride = rideController.pickupOverride.value;
              final center = pickupOverride != null
                  ? LatLng(pickupOverride.lat, pickupOverride.lng)
                  : locationController.currentLatLng.value;
              if (center == null) {
                return SizedBox(
                    height: Responsive.h(200),
                    child: const Center(child: CircularProgressIndicator()));
              }
              final dest = rideController.selectedDestination.value;
              return OsmMapView(
                center: center,
                currentLocation: center,
                destination: dest != null ? LatLng(dest.lat, dest.lng) : null,
                height: Responsive.h(220),
                borderRadius: 0,
              );
            }),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(Responsive.pagePadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('From',
                            style: TextStyle(
                                fontSize: Responsive.sp(13),
                                color: AppColors.textGrey)),
                        Obx(() => rideController.pickupOverride.value != null
                            ? TextButton(
                                onPressed: () {
                                  rideController.useCurrentLocationForPickup();
                                  _fromController.clear();
                                },
                                child: Text('Use current location',
                                    style:
                                        TextStyle(fontSize: Responsive.sp(12))),
                              )
                            : const SizedBox.shrink()),
                      ],
                    ),
                    SizedBox(height: Responsive.h(6)),

                    Obx(() {
                      final override = rideController.pickupOverride.value;
                      if (override == null && _fromController.text.isEmpty) {
                        _fromController.text =
                            locationController.currentAddress.value;
                      }
                      return TextField(
                        controller: _fromController,
                        onChanged: rideController.onPickupChanged,
                        decoration: InputDecoration(
                          hintText: 'Search pickup location',
                          prefixIcon: const Icon(Icons.my_location,
                              color: AppColors.primary),
                          filled: true,
                          fillColor: AppColors.scaffoldGrey,
                          border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(Responsive.w(12)),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      );
                    }),
                    Obx(() {
                      if (rideController.isSearchingPickup.value) {
                        return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: LinearProgressIndicator());
                      }
                      if (rideController.pickupSuggestions.isEmpty)
                        return const SizedBox.shrink();
                      return Container(
                        margin: EdgeInsets.only(top: Responsive.h(6)),
                        decoration: BoxDecoration(
                            border: Border.all(color: AppColors.border),
                            borderRadius:
                                BorderRadius.circular(Responsive.w(12))),
                        child: Column(
                          children:
                              rideController.pickupSuggestions.map((place) {
                            return ListTile(
                              dense: true,
                              leading: const Icon(Icons.place_outlined,
                                  color: AppColors.primary),
                              title: Text(place.displayName,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style:
                                      TextStyle(fontSize: Responsive.sp(13))),
                              onTap: () {
                                rideController.selectPickup(place);
                                _fromController.text = place.displayName;
                              },
                            );
                          }).toList(),
                        ),
                      );
                    }),
                    SizedBox(height: Responsive.h(16)),

                    Text('To',
                        style: TextStyle(
                            fontSize: Responsive.sp(13),
                            color: AppColors.textGrey)),
                    SizedBox(height: Responsive.h(6)),
                    TextField(
                      controller: _toController,
                      onChanged: rideController.onDestinationChanged,
                      decoration: InputDecoration(
                        hintText: 'Search destination',
                        prefixIcon: const Icon(Icons.location_on_outlined,
                            color: AppColors.danger),
                        filled: true,
                        fillColor: AppColors.scaffoldGrey,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(Responsive.w(12)),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    Obx(() {
                      if (rideController.isSearchingPlaces.value) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: LinearProgressIndicator(),
                        );
                      }
                      if (rideController.destinationSuggestions.isEmpty)
                        return const SizedBox.shrink();
                      return Container(
                        margin: EdgeInsets.only(top: Responsive.h(6)),
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.border),
                          borderRadius: BorderRadius.circular(Responsive.w(12)),
                        ),
                        child: Column(
                          children: rideController.destinationSuggestions
                              .map((place) {
                            return ListTile(
                              dense: true,
                              leading: const Icon(Icons.place_outlined,
                                  color: AppColors.primary),
                              title: Text(
                                place.displayName,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: Responsive.sp(13)),
                              ),
                              onTap: () {
                                rideController.selectDestination(place);
                                _toController.text = place.displayName;
                              },
                            );
                          }).toList(),
                        ),
                      );
                    }),
                    SizedBox(height: Responsive.h(16)),

                    Text('Date',
                        style: TextStyle(
                            fontSize: Responsive.sp(13),
                            color: AppColors.textGrey)),
                    SizedBox(height: Responsive.h(6)),
                    Obx(() => _ReadOnlyField(
                          icon: Icons.calendar_today_outlined,
                          text: DateFormat('MMM d, yyyy')
                              .format(rideController.rideDate.value),
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: rideController.rideDate.value,
                              firstDate: DateTime.now(),
                              lastDate:
                                  DateTime.now().add(const Duration(days: 60)),
                            );
                            if (picked != null)
                              rideController.rideDate.value = picked;
                          },
                        )),
                    SizedBox(height: Responsive.h(28)),

                    // Button 1: Search Existing Rides
                    SizedBox(
                      width: double.infinity,
                      height: Responsive.h(52),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(Responsive.w(12))),
                        ),
                        onPressed: () {
                          if (rideController.selectedDestination.value ==
                                  null &&
                              _toController.text.trim().isEmpty) {
                            Get.snackbar('Select destination',
                                'Please choose where you want to go.');
                            return;
                          }
                          final effectiveFrom = rideController
                                  .pickupOverride.value?.displayName ??
                              locationController.currentAddress.value;
                          final effectiveTo = rideController
                                  .selectedDestination.value?.displayName ??
                              _toController.text.trim();
                          Get.toNamed(AppRoutes.searchResult, arguments: {
                            'from': effectiveFrom,
                            'to': effectiveTo,
                          });
                        },
                        child: Text('Search Rides',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: Responsive.sp(16),
                                fontWeight: FontWeight.w600)),
                      ),
                    ),
                    SizedBox(height: Responsive.h(12)),

                    // Button 2: Post Request directly to Drivers
                    SizedBox(
                      width: double.infinity,
                      height: Responsive.h(52),
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                              color: AppColors.primary, width: 1.5),
                          shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(Responsive.w(12))),
                        ),
                        onPressed: _isPostingRequest ? null : _postRideRequest,
                        child: _isPostingRequest
                            ? const CircularProgressIndicator(
                                color: AppColors.primary)
                            : Text('Request Ride (Post Request)',
                                style: TextStyle(
                                    color: AppColors.primary,
                                    fontSize: Responsive.sp(15),
                                    fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReadOnlyField extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback? onTap;
  const _ReadOnlyField({required this.icon, required this.text, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Responsive.w(12)),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
            horizontal: Responsive.w(14), vertical: Responsive.h(14)),
        decoration: BoxDecoration(
          color: AppColors.scaffoldGrey,
          borderRadius: BorderRadius.circular(Responsive.w(12)),
        ),
        child: Row(
          children: [
            Icon(icon, size: Responsive.w(18), color: AppColors.textGrey),
            SizedBox(width: Responsive.w(10)),
            Expanded(
              child: Text(text,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: Responsive.sp(14), color: AppColors.textDark)),
            ),
          ],
        ),
      ),
    );
  }
}
