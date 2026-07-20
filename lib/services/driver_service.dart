import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/posted_ride_model.dart';
import '../models/ride_model.dart';
import 'notification_service.dart';

/// Handles every Firestore read/write for the Driver Module:
/// publishing rides, viewing/accepting/rejecting requests, live location
/// broadcast during a trip, and earnings/history.
class DriverService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final NotificationService _notifications = NotificationService();

  String get _uid => _auth.currentUser?.uid ?? '';

  CollectionReference<Map<String, dynamic>> get _postedRides => _db.collection('driverPostedRides');
  CollectionReference<Map<String, dynamic>> get _rides => _db.collection('rides');
  DocumentReference<Map<String, dynamic>> get _driverDoc => _db.collection('users').doc(_uid);

  // ---- Online / Offline toggle ----

  Future<void> setOnlineStatus(bool isOnline) async {
    await _driverDoc.set({'isOnline': isOnline}, SetOptions(merge: true));
  }

  Stream<bool> streamOnlineStatus() {
    return _driverDoc.snapshots().map((doc) => doc.data()?['isOnline'] ?? false);
  }

  // ---- Offer Ride (screen 21) ----

  Future<String> publishRide({
    required String driverName,
    required double driverRating,
    required String fromCity,
    required String toCity,
    required double fromLat,
    required double fromLng,
    required double toLat,
    required double toLng,
    required DateTime departureTime,
    required double pricePerSeat,
    required int seatsTotal,
    required bool isRoundTrip,
  }) async {
    final ride = PostedRideModel(
      id: '',
      driverId: _uid,
      driverName: driverName,
      driverRating: driverRating,
      fromCity: fromCity,
      toCity: toCity,
      fromLat: fromLat,
      fromLng: fromLng,
      toLat: toLat,
      toLng: toLng,
      departureTime: departureTime,
      pricePerSeat: pricePerSeat,
      seatsTotal: seatsTotal,
      seatsAvailable: seatsTotal,
      isRoundTrip: isRoundTrip,
      status: PostedRideStatus.active,
      createdAt: DateTime.now(),
    );
    final doc = await _postedRides.add(ride.toMap());
    return doc.id;
  }

  // ---- My Posted Rides (screen 22) ----

  Stream<List<PostedRideModel>> streamMyPostedRides() {
    return _postedRides
        .where('driverId', isEqualTo: _uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => PostedRideModel.fromDoc(d)).toList());
  }

  Future<void> cancelPostedRide(String postedRideId) async {
    await _postedRides.doc(postedRideId).update({'status': PostedRideStatus.cancelled.name});
  }

  // ---- Ride Requests (screen 23) ----

  /// Riders' pending requests that haven't been picked up by any driver yet.
  /// A driver can reject one without deleting it — it's just hidden for them.
  Stream<List<RideModel>> streamNewRequests() {
    return _rides
        .where('status', isEqualTo: RideStatus.requested.name)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .where((d) => !(List<String>.from(d.data()['rejectedByDrivers'] ?? [])).contains(_uid))
            .map((d) => RideModel.fromDoc(d))
            .toList());
  }

  Stream<List<RideModel>> streamMyActiveRides() {
    return _rides
        .where('driverId', isEqualTo: _uid)
        .where('status', whereIn: [RideStatus.accepted.name, RideStatus.ongoing.name]).snapshots().map(
            (snap) => snap.docs.map((d) => RideModel.fromDoc(d)).toList());
  }

  Stream<List<RideModel>> streamMyCompletedRides() {
    return _rides
        .where('driverId', isEqualTo: _uid)
        .where('status', isEqualTo: RideStatus.completed.name)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => RideModel.fromDoc(d)).toList());
  }

  Future<void> acceptRequest(String rideId, {required String driverName, required double driverRating}) async {
    await _rides.doc(rideId).update({
      'driverId': _uid,
      'driverName': driverName,
      'driverRating': driverRating,
      'status': RideStatus.accepted.name,
    });

    final ride = await _rides.doc(rideId).get();
    final riderId = ride.data()?['riderId'] as String?;
    if (riderId != null) {
      await _notifications.sendToUser(
        userId: riderId,
        title: 'Driver assigned!',
        body: '$driverName accepted your ride request.',
        data: {'rideId': rideId, 'type': 'ride_accepted'},
      );
    }
  }

  Future<void> rejectRequest(String rideId) async {
    await _rides.doc(rideId).update({
      'rejectedByDrivers': FieldValue.arrayUnion([_uid]),
    });
  }

  // ---- Start / Live Tracking / End Ride (screens 26-28) ----

  Future<void> startRide(String rideId) async {
    await _rides.doc(rideId).update({'status': RideStatus.ongoing.name});

    final ride = await _rides.doc(rideId).get();
    final riderId = ride.data()?['riderId'] as String?;
    if (riderId != null) {
      await _notifications.sendToUser(
        userId: riderId,
        title: 'Your ride has started',
        body: 'Your driver is on the way to your destination.',
        data: {'rideId': rideId, 'type': 'ride_started'},
      );
    }
  }

  /// Called repeatedly (e.g. every 5-10s via geolocator's position stream)
  /// while the driver is on a trip, so the rider's Ride Tracking map moves live.
  Future<void> updateLiveLocation(String rideId, double lat, double lng) async {
    await _rides.doc(rideId).update({'driverLat': lat, 'driverLng': lng});
  }

  Future<void> endRide(String rideId, {required double cashCollected}) async {
    await _rides.doc(rideId).update({
      'status': RideStatus.completed.name,
      'cashCollected': cashCollected,
    });
    await _driverDoc.update({
      'totalEarnings': FieldValue.increment(cashCollected),
      'completedRides': FieldValue.increment(1),
    });

    final ride = await _rides.doc(rideId).get();
    final riderId = ride.data()?['riderId'] as String?;
    if (riderId != null) {
      await _notifications.sendToUser(
        userId: riderId,
        title: 'Ride completed',
        body: 'You have arrived. Don\'t forget to rate your driver!',
        data: {'rideId': rideId, 'type': 'ride_completed'},
      );
    }
  }

  // ---- Earnings (screen 29) ----

  Stream<List<RideModel>> streamEarningsHistory() => streamMyCompletedRides();

  Future<Map<String, dynamic>> getEarningsSummary() async {
    final doc = await _driverDoc.get();
    return {
      'totalEarnings': (doc.data()?['totalEarnings'] as num?)?.toDouble() ?? 0,
      'completedRides': doc.data()?['completedRides'] ?? 0,
    };
  }
}
