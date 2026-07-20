import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';
import '../routes/app_routes.dart';

/// TODO: paste the Vercel endpoint URL from DEPLOY.md step 6.
const String _notifyEndpoint =
    'https://no-kappa-gray.vercel.app/api/send-notification';
const String _notifySharedSecret =
    'YOUR_SECRET_HERE'; // Jo Step 1 me NOTIFY_SHARED_SECRET rakha tha

/// TODO: same shared secret you set as NOTIFY_SHARED_SECRET on Vercel.
/// (Yes, this lives in the app - see the note in send-notification.js:
/// worst case if it leaks is spam notifications, not data access, because
/// the actual Firebase Admin key never leaves the Vercel server.)

/// Must be a TOP-LEVEL function (not inside a class) - this is how
/// firebase_messaging requires background handlers to be registered.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // No Firestore/UI work needed here - just receiving the message is
  // enough for the OS to show the system notification when data-only
  // messages aren't used. Kept intentionally minimal.
}

/// Handles everything push-notification related:
/// - requesting permission
/// - saving/refreshing the FCM token onto users/{uid}
/// - showing a local notification when a push arrives while the app is open
/// - navigating to the right screen when a notification is tapped
/// - calling the Vercel endpoint to actually send a push to someone else
class NotificationService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static const _channel = AndroidNotificationChannel(
    'rideshare_default',
    'RideShare Notifications',
    description: 'Ride status updates (accepted, arrived, completed, etc).',
    importance: Importance.high,
  );

  /// Call once from main.dart after Firebase.initializeApp().
  Future<void> init() async {
    await _messaging.requestPermission(alert: true, badge: true, sound: true);

    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);

    await _localNotifications.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
      onDidReceiveNotificationResponse: (response) {
        final rideId = response.payload;
        if (rideId != null && rideId.isNotEmpty) {
          _navigateForRide(rideId);
        }
      },
    );

    // Save token now, and again whenever FCM rotates it.
    await _saveTokenForCurrentUser();
    _messaging.onTokenRefresh.listen((_) => _saveTokenForCurrentUser());

    // App open & in foreground - FCM does NOT show a system notification by
    // itself in this state, so we show a local one manually.
    FirebaseMessaging.onMessage.listen((message) {
      final notification = message.notification;
      if (notification == null) return;
      _localNotifications.show(
        notification.hashCode,
        notification.title,
        notification.body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channel.id,
            _channel.name,
            channelDescription: _channel.description,
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        payload: message.data['rideId'],
      );
    });

    // App was in background and user tapped the system notification.
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      final rideId = message.data['rideId'];
      if (rideId != null) _navigateForRide(rideId);
    });

    // App was fully killed and opened via tapping the notification.
    final initialMessage = await _messaging.getInitialMessage();
    final rideId = initialMessage?.data['rideId'];
    if (rideId != null) _navigateForRide(rideId);
  }

  void _navigateForRide(String rideId) {
    // Same target for both roles for simplicity - tweak if rider/driver
    // should land on different screens.
    Get.toNamed(AppRoutes.rideTracking, arguments: rideId);
  }

  Future<void> _saveTokenForCurrentUser() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    final token = await _messaging.getToken();
    if (token == null) return;
    await _firestore.collection('users').doc(uid).set(
      {'fcmToken': token},
      SetOptions(merge: true),
    );
  }

  /// Fetches [userId]'s saved FCM token and asks the Vercel endpoint to
  /// push a notification to them. Safe to call and ignore failures - a
  /// missed push notification should never block the actual ride action.
  Future<void> sendToUser({
    required String userId,
    required String title,
    required String body,
    Map<String, String>? data,
  }) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      final token = doc.data()?['fcmToken'] as String?;
      if (token == null) return;

      await http.post(
        Uri.parse(_notifyEndpoint),
        headers: {
          'Content-Type': 'application/json',
          'x-notify-secret': _notifySharedSecret,
        },
        body: jsonEncode({
          'token': token,
          'title': title,
          'body': body,
          'data': data ?? {},
        }),
      );
    } catch (_) {
      // Deliberately swallowed - notification failures shouldn't surface
      // as errors to the ride flow itself.
    }
  }
}
