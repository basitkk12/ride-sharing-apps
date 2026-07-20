import 'package:cloud_firestore/cloud_firestore.dart';

enum PostedRideStatus { active, completed, cancelled }

PostedRideStatus postedRideStatusFromString(String value) {
  return PostedRideStatus.values.firstWhere(
    (e) => e.name == value,
    orElse: () => PostedRideStatus.active,
  );
}

/// A ride a driver has offered/published (design screens 21-22: Offer Ride,
/// My Posted Rides). Riders discover these via `RideService.streamAvailableRides`.
class PostedRideModel {
  final String id;
  final String driverId;
  final String driverName;
  final double driverRating;
  final String fromCity;
  final String toCity;
  final double fromLat;
  final double fromLng;
  final double toLat;
  final double toLng;
  final DateTime departureTime;
  final double pricePerSeat;
  final int seatsTotal;
  final int seatsAvailable;
  final bool isRoundTrip;
  final PostedRideStatus status;
  final DateTime createdAt;

  const PostedRideModel({
    required this.id,
    required this.driverId,
    required this.driverName,
    required this.driverRating,
    required this.fromCity,
    required this.toCity,
    required this.fromLat,
    required this.fromLng,
    required this.toLat,
    required this.toLng,
    required this.departureTime,
    required this.pricePerSeat,
    required this.seatsTotal,
    required this.seatsAvailable,
    required this.isRoundTrip,
    required this.status,
    required this.createdAt,
  });

  factory PostedRideModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return PostedRideModel(
      id: doc.id,
      driverId: data['driverId'] ?? '',
      driverName: data['driverName'] ?? '',
      driverRating: (data['driverRating'] as num?)?.toDouble() ?? 4.5,
      fromCity: data['fromCity'] ?? '',
      toCity: data['toCity'] ?? '',
      fromLat: (data['fromLat'] as num?)?.toDouble() ?? 0,
      fromLng: (data['fromLng'] as num?)?.toDouble() ?? 0,
      toLat: (data['toLat'] as num?)?.toDouble() ?? 0,
      toLng: (data['toLng'] as num?)?.toDouble() ?? 0,
      departureTime: (data['departureTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
      pricePerSeat: (data['price'] as num?)?.toDouble() ?? 0,
      seatsTotal: data['seatsTotal'] ?? 1,
      seatsAvailable: data['seatsAvailable'] ?? 1,
      isRoundTrip: data['isRoundTrip'] ?? false,
      status: postedRideStatusFromString(data['status'] ?? 'active'),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'driverId': driverId,
        'driverName': driverName,
        'driverRating': driverRating,
        'fromCity': fromCity,
        'toCity': toCity,
        'fromLat': fromLat,
        'fromLng': fromLng,
        'toLat': toLat,
        'toLng': toLng,
        'departureTime': Timestamp.fromDate(departureTime),
        'price': pricePerSeat,
        'seatsTotal': seatsTotal,
        'seatsAvailable': seatsAvailable,
        'isRoundTrip': isRoundTrip,
        'status': status.name,
        'createdAt': FieldValue.serverTimestamp(),
      };
}
