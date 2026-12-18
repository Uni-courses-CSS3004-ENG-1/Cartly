import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart' show LatLng;

/// A place on the map with a readable address.
class DeliveryPlace {
  const DeliveryPlace({
    required this.point,
    required this.street,
    required this.city,
  });

  final LatLng point;
  final String street;
  final String city;
}

/// GPS + address lookup for the checkout map.
class LocationService {
  // Created on first use: the plugin only exists on iOS and Android.
  late final _geocoding = Geocoding();

  /// Narxoz University, Almaty: where the map starts before GPS.
  static const almaty = LatLng(43.2353, 76.9097);

  /// Asks for permission if needed, then returns the phone's position.
  /// Throws a short message the UI can show.
  Future<LatLng> currentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw 'Location is turned off. Turn it on in Settings.';
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw 'Cartly needs location access to find your address.';
    }
    if (permission == LocationPermission.deniedForever) {
      throw 'Location access is off for Cartly. Allow it in Settings.';
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 15),
      ),
    );
    return LatLng(position.latitude, position.longitude);
  }

  /// Turns coordinates into "Abay Ave 10" + "Almaty".
  Future<DeliveryPlace> placeAt(LatLng point) async {
    try {
      final marks = await _geocoding.placemarkFromCoordinates(
        point.latitude,
        point.longitude,
      );
      final mark = marks.first;
      final street = [
        mark.thoroughfare,
        mark.subThoroughfare,
      ].whereType<String>().where((part) => part.isNotEmpty).join(' ');
      return DeliveryPlace(
        point: point,
        street: street.isNotEmpty ? street : (mark.name ?? ''),
        city: mark.locality ?? mark.administrativeArea ?? '',
      );
    } catch (_) {
      // No address found (sea, desert, no internet): keep the pin anyway.
      return DeliveryPlace(point: point, street: '', city: '');
    }
  }
}
