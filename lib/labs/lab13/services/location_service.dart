import 'package:geolocator/geolocator.dart';

enum LocationProblem { serviceDisabled, denied, deniedForever }

class LocationException implements Exception {
  const LocationException(this.problem);

  final LocationProblem problem;

  String get message => switch (problem) {
    LocationProblem.serviceDisabled => 'GPS is turned off. Please enable it.',
    LocationProblem.denied => 'Location permission was denied.',
    LocationProblem.deniedForever =>
      'Location is blocked. Allow it in Settings.',
  };
}

Future<Position> getCurrentPosition() async {
  if (!await Geolocator.isLocationServiceEnabled()) {
    throw const LocationException(LocationProblem.serviceDisabled);
  }

  var permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }

  if (permission == LocationPermission.denied) {
    throw const LocationException(LocationProblem.denied);
  }
  if (permission == LocationPermission.deniedForever) {
    throw const LocationException(LocationProblem.deniedForever);
  }

  return Geolocator.getCurrentPosition(
    locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
  );
}
