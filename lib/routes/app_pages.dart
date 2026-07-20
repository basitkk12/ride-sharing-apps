import 'package:get/get.dart';
import 'package:rideshare/screens/ai_chat-screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/select_role_screen.dart';
import '../screens/auth/signup_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/rider/book_ride_screen.dart';
import '../screens/rider/booking_confirmation_screen.dart';
import '../screens/rider/chat_screen.dart';
import '../screens/rider/ride_details_screen.dart';
import '../screens/rider/ride_history_screen.dart';
import '../screens/rider/ride_tracking_screen.dart';
import '../screens/rider/rider_home_screen.dart';
import '../screens/rider/rate_driver_screen.dart';
import '../screens/rider/search_result_screen.dart';
import '../screens/rider/search_ride_screen.dart';
import '../screens/rider/chat_list_screen.dart';
import '../screens/driver/chat_list_screen.dart';
import '../screens/common/profile_screen.dart';
import '../screens/common/edit_profile_screen.dart';
import '../screens/common/notifications_screen.dart';
import '../screens/common/settings_screen.dart';
import '../screens/common/help_support_screen.dart';
import '../screens/common/about_app_screen.dart';
import '../screens/driver/accept_reject_screen.dart';
import '../screens/driver/driver_dashboard_screen.dart';
import '../screens/driver/earnings_screen.dart';
import '../screens/driver/end_ride_screen.dart';
import '../screens/driver/live_tracking_driver_screen.dart';
import '../screens/driver/my_posted_rides_screen.dart';
import '../screens/driver/offer_ride_screen.dart';
import '../screens/driver/passenger_details_screen.dart';
import '../screens/driver/ride_requests_screen.dart';
import '../screens/driver/start_ride_screen.dart';
import '../screens/splash/splash_screen.dart';
import 'app_routes.dart';

class AppPages {
  AppPages._();

  static final pages = [
    GetPage(name: AppRoutes.splash, page: () => const SplashScreen()),
    GetPage(name: AppRoutes.onboarding, page: () => const OnboardingScreen()),
    GetPage(name: AppRoutes.login, page: () => LoginScreen()),
    GetPage(name: AppRoutes.signup, page: () => SignUpScreen()),
    GetPage(name: AppRoutes.selectRole, page: () => SelectRoleScreen()),

    // AI Chat Support Route Fixed Here
    GetPage(
      name: AppRoutes.aiChat,
      page: () => const AIChatScreen(),
    ),

    // Rider Module
    GetPage(name: AppRoutes.riderHome, page: () => RiderHomeScreen()),
    GetPage(name: AppRoutes.searchRide, page: () => const SearchRideScreen()),
    GetPage(
        name: AppRoutes.searchResult,
        page: () => SearchResultScreen(from: '', to: '')),
    GetPage(name: AppRoutes.rideDetails, page: () => RideDetailsScreen()),
    GetPage(name: AppRoutes.bookRide, page: () => BookRideScreen()),
    GetPage(
        name: AppRoutes.bookingConfirmation,
        page: () => const BookingConfirmationScreen()),
    GetPage(name: AppRoutes.rideTracking, page: () => RideTrackingScreen()),
    GetPage(name: AppRoutes.chat, page: () => ChatScreen()),
    GetPage(name: AppRoutes.rideHistory, page: () => RideHistoryScreen()),
    GetPage(name: AppRoutes.rateDriver, page: () => RateDriverScreen()),

    // Driver Module
    GetPage(
        name: AppRoutes.driverDashboard, page: () => DriverDashboardScreen()),
    GetPage(name: AppRoutes.offerRide, page: () => OfferRideScreen()),
    GetPage(name: AppRoutes.myPostedRides, page: () => MyPostedRidesScreen()),
    GetPage(name: AppRoutes.rideRequests, page: () => RideRequestsScreen()),
    GetPage(
        name: AppRoutes.passengerDetails, page: () => PassengerDetailsScreen()),
    GetPage(
        name: AppRoutes.acceptReject, page: () => const AcceptRejectScreen()),
    GetPage(name: AppRoutes.startRide, page: () => StartRideScreen()),
    GetPage(
        name: AppRoutes.liveTrackingDriver,
        page: () => const LiveTrackingDriverScreen()),
    GetPage(name: AppRoutes.endRide, page: () => EndRideScreen()),
    GetPage(name: AppRoutes.earnings, page: () => EarningsScreen()),

    // Common
    GetPage(name: AppRoutes.profile, page: () => const ProfileScreen()),
    GetPage(name: AppRoutes.editProfile, page: () => const EditProfileScreen()),
    GetPage(
        name: AppRoutes.notifications, page: () => const NotificationsScreen()),
    GetPage(name: AppRoutes.settings, page: () => SettingsScreen()),
    GetPage(name: AppRoutes.helpSupport, page: () => const HelpSupportScreen()),
    GetPage(name: AppRoutes.aboutApp, page: () => const AboutAppScreen()),
    GetPage(name: AppRoutes.riderChatList, page: () => RiderChatListScreen()),
    GetPage(name: AppRoutes.driverChatList, page: () => DriverChatListScreen()),
  ];
}
