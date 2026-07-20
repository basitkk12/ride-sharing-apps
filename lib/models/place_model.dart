class PlaceResult {
  final String displayName;
  final double lat;
  final double lng;

  const PlaceResult({required this.displayName, required this.lat, required this.lng});

  factory PlaceResult.fromJson(Map<String, dynamic> json) => PlaceResult(
        displayName: json['display_name'] ?? '',
        lat: double.parse(json['lat'].toString()),
        lng: double.parse(json['lon'].toString()),
      );
}

/// Lightweight model for a nearby available ride shown in Search Results.
class AvailableRide {
  final String driverId;
  final String driverName;
  final double driverRating;
  final DateTime departureTime;
  final double price;
  final int seatsAvailable;

  const AvailableRide({
    required this.driverId,
    required this.driverName,
    required this.driverRating,
    required this.departureTime,
    required this.price,
    required this.seatsAvailable,
  });
}
