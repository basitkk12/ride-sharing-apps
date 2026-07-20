import 'dart:async';
import 'package:get/get.dart';
import '../models/place_model.dart';
import '../models/ride_model.dart';
import '../services/location_service.dart';
import '../services/ride_service.dart';

class RideController extends GetxController {
  final RideService _rideService = RideService();
  final LocationService _locationService = LocationService();

  // Search Ride screen state
  final RxString fromAddress = ''.obs;
  final RxString toAddress = ''.obs;
  final Rx<DateTime> rideDate = DateTime.now().obs;
  final RxList<PlaceResult> destinationSuggestions = <PlaceResult>[].obs;
  final Rx<PlaceResult?> selectedDestination = Rx<PlaceResult?>(null);
  final RxBool isSearchingPlaces = false.obs;

  // Manual pickup override — lets the rider pick a different "From" location
  // instead of always being locked to their current GPS position (e.g. when
  // GPS/reverse-geocoding fails and shows "Unknown location", or they simply
  // want to book a pickup for someone else).
  final Rx<PlaceResult?> pickupOverride = Rx<PlaceResult?>(null);
  final RxList<PlaceResult> pickupSuggestions = <PlaceResult>[].obs;
  final RxBool isSearchingPickup = false.obs;

  final RxBool isBooking = false.obs;
  final RxString lastCreatedRideId = ''.obs;

  Timer? _debounce;
  Timer? _pickupDebounce;

  /// Debounced destination search so we don't hammer Nominatim on every keystroke.
  void onDestinationChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      if (query.trim().length < 3) {
        destinationSuggestions.clear();
        return;
      }
      isSearchingPlaces.value = true;
      destinationSuggestions.value = await _locationService.searchPlaces(query);
      isSearchingPlaces.value = false;
    });
  }

  void onPickupChanged(String query) {
    _pickupDebounce?.cancel();
    _pickupDebounce = Timer(const Duration(milliseconds: 500), () async {
      if (query.trim().length < 3) {
        pickupSuggestions.clear();
        return;
      }
      isSearchingPickup.value = true;
      pickupSuggestions.value = await _locationService.searchPlaces(query);
      isSearchingPickup.value = false;
    });
  }

  void selectPickup(PlaceResult place) {
    pickupOverride.value = place;
    pickupSuggestions.clear();
  }

  /// Clears the manual override so the From field goes back to following
  /// the device's live GPS location.
  void useCurrentLocationForPickup() {
    pickupOverride.value = null;
    pickupSuggestions.clear();
  }

  void selectDestination(PlaceResult place) {
    selectedDestination.value = place;
    toAddress.value = place.displayName;
    destinationSuggestions.clear();
  }

  Future<String?> confirmBooking({
    required double pickupLat,
    required double pickupLng,
    required String pickupAddress,
    required double fare,
    required int seats,
  }) async {
    if (selectedDestination.value == null) {
      Get.snackbar('Select destination', 'Please choose where you want to go.');
      return null;
    }
    try {
      isBooking.value = true;
      final rideId = await _rideService.requestRide(
        pickup: GeoPoint2(lat: pickupLat, lng: pickupLng, address: pickupAddress),
        dropoff: GeoPoint2(
          lat: selectedDestination.value!.lat,
          lng: selectedDestination.value!.lng,
          address: selectedDestination.value!.displayName,
        ),
        fare: fare,
        seats: seats,
        rideDate: rideDate.value,
      );
      lastCreatedRideId.value = rideId;
      return rideId;
    } catch (e) {
      Get.snackbar('Booking Failed', e.toString());
      return null;
    } finally {
      isBooking.value = false;
    }
  }

  @override
  void onClose() {
    _debounce?.cancel();
    _pickupDebounce?.cancel();
    super.onClose();
  }
}
