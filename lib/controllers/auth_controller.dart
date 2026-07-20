import 'package:get/get.dart';
import '../routes/app_routes.dart';
import '../services/firebase_auth_service.dart';

class AuthController extends GetxController {
  final FirebaseAuthService _authService = FirebaseAuthService();

  // ---- Text field values (bound from TextFormFields via controllers in UI) ----
  final RxBool isLoading = false.obs;
  final RxBool obscurePassword = true.obs;
  final RxString errorMessage = ''.obs;

  // Terms checkbox on Sign Up screen
  final RxBool agreedToTerms = false.obs;

  // Selected role on the "I want to join as" screen: 'rider' | 'driver' | ''
  final RxString selectedRole = ''.obs;

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  void selectRole(String role) {
    selectedRole.value = role;
  }

  void toggleTerms(bool? value) {
    agreedToTerms.value = value ?? false;
  }

  /// Central place that decides where to send the user right after any
  /// successful auth (login, signup, or Google sign-in):
  /// - already has a saved role -> go straight to their home screen
  /// - no role yet (fresh signup) -> send them to Select Role
  Future<void> _routeAfterAuth() async {
    final role = await _authService.fetchUserRole();
    if (role == 'rider') {
      Get.offAllNamed(AppRoutes.riderHome);
    } else if (role == 'driver') {
      Get.offAllNamed(AppRoutes.driverDashboard);
    } else {
      Get.offAllNamed(AppRoutes.selectRole);
    }
  }

  /// Called from the Login screen.
  Future<void> login(String emailOrPhone, String password) async {
    if (emailOrPhone.trim().isEmpty || password.isEmpty) {
      errorMessage.value = 'Please fill in all fields.';
      return;
    }
    try {
      isLoading.value = true;
      errorMessage.value = '';
      await _authService.login(emailOrPhone: emailOrPhone, password: password);
      await _routeAfterAuth();
    } catch (e) {
      errorMessage.value = _authService.mapAuthError(e);
      Get.snackbar('Login Failed', errorMessage.value);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loginWithGoogle() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final user = await _authService.signInWithGoogle();
      if (user != null) {
        await _routeAfterAuth();
      }
    } catch (e) {
      errorMessage.value = _authService.mapAuthError(e);
      Get.snackbar('Google Sign-In Failed', errorMessage.value);
    } finally {
      isLoading.value = false;
    }
  }

  /// Called from the Sign Up screen.
  Future<void> signUp({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    if (fullName.isEmpty || email.isEmpty || phone.isEmpty || password.isEmpty) {
      errorMessage.value = 'Please fill in all fields.';
      return;
    }
    if (!agreedToTerms.value) {
      errorMessage.value = 'Please agree to the Terms & Conditions.';
      return;
    }
    try {
      isLoading.value = true;
      errorMessage.value = '';
      await _authService.signUp(
        fullName: fullName,
        email: email,
        phone: phone,
        password: password,
      );
      await _routeAfterAuth();
    } catch (e) {
      errorMessage.value = _authService.mapAuthError(e);
      Get.snackbar('Sign Up Failed', errorMessage.value);
    } finally {
      isLoading.value = false;
    }
  }

  /// Called from the "I want to join as" (Select Role) screen's Continue button.
  Future<void> confirmRoleAndContinue() async {
    if (selectedRole.value.isEmpty) {
      Get.snackbar('Select a role', 'Please choose Rider or Driver to continue.');
      return;
    }
    try {
      isLoading.value = true;
      await _authService.saveUserRole(selectedRole.value);
      if (selectedRole.value == 'rider') {
        Get.offAllNamed(AppRoutes.riderHome);
      } else {
        Get.offAllNamed(AppRoutes.driverDashboard);
      }
    } catch (e) {
      Get.snackbar('Error', _authService.mapAuthError(e));
    } finally {
      isLoading.value = false;
    }
  }
}
