import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' show LatLng;

import '../theme/app_theme.dart';

/// OpenStreetMap with the Cartly pin. Tap the map to move the pin
/// (when [onTap] is set); without [onTap] it is a still preview.
class DeliveryMap extends StatelessWidget {
  const DeliveryMap({
    super.key,
    required this.point,
    this.controller,
    this.onTap,
    this.height = 190,
    this.zoom = 15,
  });

  final LatLng point;
  final MapController? controller;
  final ValueChanged<LatLng>? onTap;
  final double height;
  final double zoom;

  /// Tests have no internet, so they switch the map tiles off.
  static bool showTiles = true;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return ClipRRect(
      borderRadius: BorderRadius.circular(Radii.card),
      child: SizedBox(
        height: height,
        child: FlutterMap(
          mapController: controller,
          options: MapOptions(
            initialCenter: point,
            initialZoom: zoom,
            onTap: onTap == null ? null : (_, latLng) => onTap!(latLng),
            interactionOptions: InteractionOptions(
              flags: onTap == null
                  ? InteractiveFlag.none
                  : InteractiveFlag.all & ~InteractiveFlag.rotate,
            ),
          ),
          children: [
            if (showTiles)
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'kz.narxoz.cartly',
              ),
            MarkerLayer(
              markers: [
                Marker(
                  point: point,
                  width: 52,
                  height: 52,
                  alignment: Alignment.topCenter,
                  child: Icon(
                    Icons.location_on_rounded,
                    size: 52,
                    color: palette.brand,
                    shadows: const [
                      Shadow(color: Color(0x55000000), blurRadius: 8),
                    ],
                  ),
                ),
              ],
            ),
            // OpenStreetMap asks every map to credit its contributors.
            Align(
              alignment: Alignment.bottomRight,
              child: Container(
                margin: const EdgeInsets.all(6),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  '© OpenStreetMap contributors',
                  style: TextStyle(fontSize: 10, color: Colors.black87),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
