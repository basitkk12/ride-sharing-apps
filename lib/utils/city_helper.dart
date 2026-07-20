/// Extracts a short, comparable "city" token from a full address string
/// (e.g. from Nominatim results or the device's reverse-geocoder).
///
/// Used on both sides of the marketplace — when a driver posts a ride
/// ("Hyderabad, Sindh, Pakistan" -> "hyderabad") and when a rider searches
/// ("Hyderabad" -> "hyderabad") — so the two can actually match each other.
class CityHelper {
  CityHelper._();

  static String shortCity(String fullAddress) {
    if (fullAddress.trim().isEmpty) return '';
    return fullAddress.split(',').first.trim().toLowerCase();
  }

  /// Loose, order-independent match: true if either city string contains
  /// the other once both are normalized. Handles small formatting
  /// differences (e.g. "Hyderabad" vs "Hyderabad City") without requiring
  /// an exact Firestore equality match.
  static bool matches(String a, String b) {
    final x = shortCity(a);
    final y = shortCity(b);
    if (x.isEmpty || y.isEmpty) return false;
    return x.contains(y) || y.contains(x);
  }
}
