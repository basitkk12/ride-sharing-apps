import 'package:get/get.dart';
import '../services/driver_service.dart';

class DriverController extends GetxController {
  final DriverService _driverService = DriverService();

  final RxBool isOnline = false.obs;
  final RxDouble totalEarnings = 0.0.obs;
  final RxInt completedRides = 0.obs;
  final RxBool isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    _loadSummary();
    // Keep the online/offline switch in sync across the driver's devices/sessions.
    _driverService.streamOnlineStatus().listen((value) => isOnline.value = value);
  }

  Future<void> _loadSummary() async {
    isLoading.value = true;
    final summary = await _driverService.getEarningsSummary();
    totalEarnings.value = summary['totalEarnings'];
    completedRides.value = summary['completedRides'];
    isLoading.value = false;
  }

  Future<void> toggleOnline(bool value) async {
    isOnline.value = value;
    await _driverService.setOnlineStatus(value);
  }

  @override
  Future<void> refresh() => _loadSummary();
}
