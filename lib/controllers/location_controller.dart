import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import '../services/location_service.dart';

class LocationController extends GetxController {
  final LocationService _locationService = LocationService();

  final Rx<LatLng?> currentLatLng = Rx<LatLng?>(null);
  final RxString currentAddress = 'Fetching your location...'.obs;
  final RxBool permissionDenied = false.obs;
  final RxBool isLoading = true.obs;

  StreamSubscription<Position>? _positionSub;

  @override
  void onInit() {
    super.onInit();
    _initLocation();
  }

  Future<void> _initLocation() async {
    isLoading.value = true;
    final granted = await _locationService.ensurePermission();
    if (!granted) {
      permissionDenied.value = true;
      isLoading.value = false;
      return;
    }

    final position = await _locationService.getCurrentPosition();
    currentLatLng.value = LatLng(position.latitude, position.longitude);
    currentAddress.value = await _locationService.reverseGeocode(
      position.latitude,
      position.longitude,
    );
    isLoading.value = false;

    // Keep listening so the "you are here" marker stays live on screen.
    _positionSub = _locationService.livePositionStream().listen((pos) async {
      currentLatLng.value = LatLng(pos.latitude, pos.longitude);
    });
  }

  Future<void> refreshLocation() => _initLocation();

  @override
  void onClose() {
    _positionSub?.cancel();
    super.onClose();
  }
}
