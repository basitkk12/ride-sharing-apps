import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../utils/app_colors.dart';

/// A drop-in, free replacement for a Google Map view.
/// Uses OpenStreetMap raster tiles (no API key, no billing account needed).
///
/// - [center]: initial camera position
/// - [currentLocation]: shows a blue "you are here" dot
/// - [driverLocation]: shows a car marker (used during live ride tracking)
/// - [routePoints]: draws a polyline between pickup & dropoff
class OsmMapView extends StatelessWidget {
  final LatLng center;
  final LatLng? currentLocation;
  final LatLng? destination;
  final LatLng? driverLocation;
  final List<LatLng>? routePoints;
  final double zoom;
  final double height;
  final double borderRadius;

  const OsmMapView({
    super.key,
    required this.center,
    this.currentLocation,
    this.destination,
    this.driverLocation,
    this.routePoints,
    this.zoom = 14,
    this.height = 220,
    this.borderRadius = 16,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        height: height,
        child: FlutterMap(
          options: MapOptions(
            initialCenter: center,
            initialZoom: zoom,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.pinchZoom | InteractiveFlag.drag,
            ),
          ),
          children: [
            // Free OpenStreetMap tile layer — this replaces Google Maps tiles.
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.rideshare.app',
              maxZoom: 19,
            ),
            if (routePoints != null && routePoints!.length > 1)
              PolylineLayer(
                polylines: [
                  Polyline(
                      points: routePoints!,
                      strokeWidth: 4,
                      color: AppColors.primary),
                ],
              ),
            MarkerLayer(
              markers: [
                if (currentLocation != null)
                  Marker(
                    point: currentLocation!,
                    width: 40,
                    height: 40,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              blurRadius: 6),
                        ],
                      ),
                      child: const Icon(Icons.person,
                          color: Colors.white, size: 18),
                    ),
                  ),
                if (destination != null)
                  Marker(
                    point: destination!,
                    width: 40,
                    height: 40,
                    child: const Icon(Icons.location_on_rounded,
                        color: AppColors.danger, size: 38),
                  ),
                if (driverLocation != null)
                  Marker(
                    point: driverLocation!,
                    width: 44,
                    height: 44,
                    child: Container(
                      decoration: const BoxDecoration(
                          color: Colors.white, shape: BoxShape.circle),
                      padding: const EdgeInsets.all(6),
                      child: const Icon(Icons.local_taxi_rounded,
                          color: AppColors.accentOrange, size: 26),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
