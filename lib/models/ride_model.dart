import 'package:cloud_firestore/cloud_firestore.dart';

enum RideStatus { requested, accepted, ongoing, completed, cancelled }

RideStatus rideStatusFromString(String value) {
  return RideStatus.values.firstWhere(
    (e) => e.name == value,
    orElse: () => RideStatus.requested,
  );
}

class GeoPoint2 {
  final double lat;
  final double lng;
  final String address;

  const GeoPoint2({required this.lat, required this.lng, required this.address});

  Map<String, dynamic> toMap() => {'lat': lat, 'lng': lng, 'address': address};

  factory GeoPoint2.fromMap(Map<String, dynamic> map) => GeoPoint2(
        lat: (map['lat'] as num).toDouble(),
        lng: (map['lng'] as num).toDouble(),
        address: map['address'] ?? '',
      );
}

class RideModel {
  final String id;
  final String riderId;
  final String? driverId;
  final String? driverName;
  final double? driverRating;
  final GeoPoint2 pickup;
  final GeoPoint2 dropoff;
  final RideStatus status;
  final double fare;
  final int seats;
  final DateTime rideDate;
  final DateTime createdAt;
  final double? driverLat; // updated live while ride is ongoing
  final double? driverLng;

  const RideModel({
    required this.id,
    required this.riderId,
    this.driverId,
    this.driverName,
    this.driverRating,
    required this.pickup,
    required this.dropoff,
    required this.status,
    required this.fare,
    required this.seats,
    required this.rideDate,
    required this.createdAt,
    this.driverLat,
    this.driverLng,
  });

  factory RideModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return RideModel(
      id: doc.id,
      riderId: data['riderId'] ?? '',
      driverId: data['driverId'],
      driverName: data['driverName'],
      driverRating: (data['driverRating'] as num?)?.toDouble(),
      pickup: GeoPoint2.fromMap(Map<String, dynamic>.from(data['pickup'])),
      dropoff: GeoPoint2.fromMap(Map<String, dynamic>.from(data['dropoff'])),
      status: rideStatusFromString(data['status'] ?? 'requested'),
      fare: (data['fare'] as num?)?.toDouble() ?? 0,
      seats: data['seats'] ?? 1,
      rideDate: (data['rideDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      driverLat: (data['driverLat'] as num?)?.toDouble(),
      driverLng: (data['driverLng'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toMap() => {
        'riderId': riderId,
        'driverId': driverId,
        'driverName': driverName,
        'driverRating': driverRating,
        'pickup': pickup.toMap(),
        'dropoff': dropoff.toMap(),
        'status': status.name,
        'fare': fare,
        'seats': seats,
        'rideDate': Timestamp.fromDate(rideDate),
        'createdAt': FieldValue.serverTimestamp(),
      };
}
