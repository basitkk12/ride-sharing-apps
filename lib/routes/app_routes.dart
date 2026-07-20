abstract class AppRoutes {
  AppRoutes._();

  static const splash = '/splash';
  static const onboarding =
      '/onboarding'; // hosts all 3 onboarding slides via PageView
  static const login = '/login';
  static const signup = '/signup';
  static const selectRole = '/select-role';

  // Placeholder destinations after role selection (build these next)
  static const riderHome = '/rider-home';
  static const driverDashboard = '/driver-dashboard';
  static const aiChat = '/aiChat';

  // Rider Module
  static const searchRide = '/search-ride';
  static const searchResult = '/search-result';
  static const rideDetails = '/ride-details';
  static const bookRide = '/book-ride';
  static const bookingConfirmation = '/booking-confirmation';
  static const rideTracking = '/ride-tracking';
  static const chat = '/chat';
  static const rideHistory = '/ride-history';
  static const rateDriver = '/rate-driver';
  static const profile = '/profile';
  static const editProfile = '/edit-profile';
  static const notifications = '/notifications';
  static const settings = '/settings';
  static const helpSupport = '/help-support';
  static const aboutApp = '/about-app';
  static const riderChatList = '/rider-chat-list';
  static const driverChatList = '/driver-chat-list';

  // Driver Module
  static const offerRide = '/offer-ride';
  static const myPostedRides = '/my-posted-rides';
  static const rideRequests = '/ride-requests';
  static const passengerDetails = '/passenger-details';
  static const acceptReject = '/accept-reject';
  static const startRide = '/start-ride';
  static const liveTrackingDriver = '/live-tracking-driver';
  static const endRide = '/end-ride';
  static const earnings = '/earnings';
}
