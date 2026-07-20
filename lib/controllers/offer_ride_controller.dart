import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import '../models/place_model.dart';
import '../services/driver_service.dart';
import '../services/location_service.dart';
import '../utils/city_helper.dart';

class OfferRideController extends GetxController {
  final DriverService _driverService = DriverService();
  final LocationService _locationService = LocationService();

  final RxBool isRoundTrip = false.obs;

  final RxString fromAddress = ''.obs;
  final Rx<PlaceResult?> fromPlace = Rx<PlaceResult?>(null);
  final RxList<PlaceResult> fromSuggestions = <PlaceResult>[].obs;

  final RxString toAddress = ''.obs;
  final Rx<PlaceResult?> toPlace = Rx<PlaceResult?>(null);
  final RxList<PlaceResult> toSuggestions = <PlaceResult>[].obs;

  final Rx<DateTime> departureDate = DateTime.now().obs;
  final RxString departureTimeLabel = '10:00 AM'.obs;

  final RxInt seats = 3.obs;
  final RxDouble pricePerSeat = 1200.0.obs;
  final RxBool isPublishing = false.obs;

  Timer? _fromDebounce;
  Timer? _toDebounce;

  void onFromChanged(String query) {
    _fromDebounce?.cancel();
    _fromDebounce = Timer(const Duration(milliseconds: 500), () async {
      if (query.trim().length < 3) {
        fromSuggestions.clear();
        return;
      }
      fromSuggestions.value = await _locationService.searchPlaces(query);
    });
  }

  void onToChanged(String query) {
    _toDebounce?.cancel();
    _toDebounce = Timer(const Duration(milliseconds: 500), () async {
      if (query.trim().length < 3) {
        toSuggestions.clear();
        return;
      }
      toSuggestions.value = await _locationService.searchPlaces(query);
    });
  }

  void selectFrom(PlaceResult place) {
    fromPlace.value = place;
    fromAddress.value = place.displayName;
    fromSuggestions.clear();
  }

  void selectTo(PlaceResult place) {
    toPlace.value = place;
    toAddress.value = place.displayName;
    toSuggestions.clear();
  }

  Future<bool> publishRide() async {
    if (fromPlace.value == null || toPlace.value == null) {
      Get.snackbar('Missing details', 'Please select both pickup and destination.');
      return false;
    }
    try {
      isPublishing.value = true;
      final user = FirebaseAuth.instance.currentUser;
      await _driverService.publishRide(
        driverName: user?.displayName ?? 'Driver',
        driverRating: 4.8,
        fromCity: CityHelper.shortCity(fromPlace.value!.displayName),
        toCity: CityHelper.shortCity(toPlace.value!.displayName),
        fromLat: fromPlace.value!.lat,
        fromLng: fromPlace.value!.lng,
        toLat: toPlace.value!.lat,
        toLng: toPlace.value!.lng,
        departureTime: departureDate.value,
        pricePerSeat: pricePerSeat.value,
        seatsTotal: seats.value,
        isRoundTrip: isRoundTrip.value,
      );
      return true;
    } catch (e) {
      Get.snackbar('Failed to publish', e.toString());
      return false;
    } finally {
      isPublishing.value = false;
    }
  }

  @override
  void onClose() {
    _fromDebounce?.cancel();
    _toDebounce?.cancel();
    super.onClose();
  }
}
