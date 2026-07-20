import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import '../models/place_model.dart';

/// Wraps everything location-related using 100% free tools:
/// - `geolocator` for GPS position + live position stream (no API key, no billing)
/// - OpenStreetMap's Nominatim for both text search AND reverse-geocoding
///   (free, works on every platform — Android, iOS, AND Web)
class LocationService {
  /// Checks & requests location permission, and ensures location services are on.
  /// Returns true if permission is granted and usable.
  Future<bool> ensurePermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return false;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return false;
    }
    if (permission == LocationPermission.deniedForever) return false;

    return true;
  }

  Future<Position> getCurrentPosition() async {
    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
  }

  /// Live location stream — updates whenever the device moves more than
  /// [distanceFilterMeters]. Used for the rider's "you are here" dot and
  /// for streaming a driver's live position during an active ride.
  Stream<Position> livePositionStream({int distanceFilterMeters = 10}) {
    return Geolocator.getPositionStream(
      locationSettings: LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: distanceFilterMeters,
      ),
    );
  }

  /// Converts lat/lng into a human-readable address using OpenStreetMap's
  /// free Nominatim reverse-geocoding endpoint.
  ///
  /// NOTE: we deliberately don't use the `geocoding` package here — it only
  /// talks to the native Android/iOS geocoder and silently fails on Flutter
  /// Web (returns nothing), which is what produced "Unknown location" when
  /// running in a browser. Nominatim works identically on every platform.
  Future<String> reverseGeocode(double lat, double lng) async {
    try {
      final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse'
        '?lat=$lat&lon=$lng&format=json&zoom=16&addressdetails=0',
      );
      final response = await http.get(
        uri,
        headers: {'User-Agent': 'RideShareApp/1.0 (contact: support@rideshare.app)'},
      );
      if (response.statusCode != 200) return 'Unknown location';

      final data = jsonDecode(response.body);
      final displayName = data['display_name'] as String?;
      if (displayName == null || displayName.isEmpty) return 'Unknown location';
      return displayName;
    } catch (_) {
      return 'Unknown location';
    }
  }

  /// Free text search for destinations using OpenStreetMap's Nominatim API.
  /// No API key needed — just requires a descriptive User-Agent per OSM policy.
  Future<List<PlaceResult>> searchPlaces(String query) async {
    if (query.trim().isEmpty) return [];

    final uri = Uri.parse(
      'https://nominatim.openstreetmap.org/search'
      '?q=${Uri.encodeComponent(query)}&format=json&limit=6&addressdetails=0',
    );

    final response = await http.get(
      uri,
      headers: {'User-Agent': 'RideShareApp/1.0 (contact: support@rideshare.app)'},
    );

    if (response.statusCode != 200) return [];

    final List<dynamic> data = jsonDecode(response.body);
    return data.map((e) => PlaceResult.fromJson(e)).toList();
  }
}
