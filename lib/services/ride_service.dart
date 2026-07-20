import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/ride_model.dart';
import '../models/place_model.dart';

class RideService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _uid => _auth.currentUser?.uid ?? '';

  CollectionReference<Map<String, dynamic>> get _rides =>
      _db.collection('rides');

  /// Request a new ride from Rider side
  Future<String> requestRide({
    required GeoPoint2 pickup,
    required GeoPoint2 dropoff,
    required double fare,
    required int seats,
    required DateTime rideDate,
    String? riderName,
  }) async {
    final rideData = {
      'riderId': _uid,
      'riderName': riderName ?? _auth.currentUser?.displayName ?? 'Rider',
      'pickup': {
        'address': pickup.address,
        'latitude': pickup.lat,
        'longitude': pickup.lng,
      },
      'dropoff': {
        'address': dropoff.address,
        'latitude': dropoff.lat,
        'longitude': dropoff.lng,
      },
      'fare': fare,
      'seats': seats,
      'status': 'pending', // Pending status so drivers/search can listen
      'rideDate': Timestamp.fromDate(rideDate),
      'createdAt': FieldValue.serverTimestamp(),
    };

    final doc = await _rides.add(rideData);
    return doc.id;
  }

  /// FIX FOR SCREENSHOT ERROR: Stream available rides based on 'from' and 'to' filters
  Stream<List<RideModel>> streamAvailableRides({
    required String from,
    required String to,
  }) {
    return _rides
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) {
            try {
              return RideModel.fromDoc(doc);
            } catch (e) {
              return null;
            }
          })
          .whereType<RideModel>()
          .where((ride) {
            if (from.isEmpty && to.isEmpty) return true;
            final matchFrom = from.isEmpty ||
                ride.pickup.address.toLowerCase().contains(from.toLowerCase());
            final matchTo = to.isEmpty ||
                ride.dropoff.address.toLowerCase().contains(to.toLowerCase());
            return matchFrom && matchTo;
          })
          .toList();
    });
  }

  /// Real-Time Pending Requests Stream for Drivers
  Stream<List<RideModel>> streamNewRequests() {
    return _rides
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) {
            try {
              return RideModel.fromDoc(doc);
            } catch (e) {
              return null;
            }
          })
          .whereType<RideModel>()
          .toList();
    });
  }

  /// Stream user ride history
  Stream<List<RideModel>> streamRideHistory() {
    return _rides.where('riderId', isEqualTo: _uid).snapshots().map((snapshot) {
      final list = snapshot.docs
          .map((doc) {
            try {
              return RideModel.fromDoc(doc);
            } catch (e) {
              return null;
            }
          })
          .whereType<RideModel>()
          .toList();

      list.sort((a, b) => (b.rideDate ?? DateTime.now())
          .compareTo(a.rideDate ?? DateTime.now()));
      return list;
    });
  }

  /// Single ride live stream
  Stream<RideModel> streamRide(String rideId) {
    return _rides.doc(rideId).snapshots().map((doc) => RideModel.fromDoc(doc));
  }

  /// Complete Ride Action
  Future<void> completeRide(String rideId) async {
    await _rides.doc(rideId).update({'status': 'completed'});
  }

  /// Cancel Ride Action
  Future<void> cancelRide(String rideId) async {
    await _rides.doc(rideId).update({'status': 'cancelled'});
  }

  /// Rate Driver Action
  Future<void> rateDriver(String rideId,
      {required double rating, String? review}) async {
    await _rides.doc(rideId).update({
      'riderRating': rating,
      'riderReview': review,
    });
  }

  // ---- Chat Subcollection ----

  Future<void> sendMessage(String rideId, String text) async {
    if (text.trim().isEmpty) return;
    await _rides.doc(rideId).collection('messages').add({
      'senderId': _uid,
      'text': text.trim(),
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<Map<String, dynamic>>> streamMessages(String rideId) {
    return _rides
        .doc(rideId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snap) => snap.docs.map((d) => d.data()).toList());
  }
}
