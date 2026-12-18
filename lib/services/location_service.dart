import 'package:geolocator/geolocator.dart';

/// What went wrong while asking for the position.
enum LocationProblem { serviceDisabled, denied, permanentlyDenied, failed }

class LocationException implements Exception {
  LocationException(this.problem, this.message);

  final LocationProblem problem;
  final String message;

  @override
  String toString() => message;
}

/// LW13: GPS with geolocator. Optional for the diary: the user can always
/// save a moment without it.
class LocationService {
  /// Checks the phone's location switch, asks for permission if needed and
  /// returns the current position. Every problem becomes a LocationException.
  Future<Position> getCurrentPosition() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw LocationException(
        LocationProblem.serviceDisabled,
        'Location services are turned off. Turn them on to add your location.',
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw LocationException(
        LocationProblem.denied,
        'Location permission was denied. You can still save the moment without it.',
      );
    }
    if (permission == LocationPermission.deniedForever) {
      throw LocationException(
        LocationProblem.permanentlyDenied,
        'Location permission is blocked. Allow it in the app settings, '
        'or save the moment without a location.',
      );
    }

    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
    } catch (e) {
      throw LocationException(
        LocationProblem.failed,
        'Could not get your position. Try again outdoors or save without it.',
      );
    }
  }

  Future<void> openLocationSettings() => Geolocator.openLocationSettings();

  Future<void> openAppSettings() => Geolocator.openAppSettings();
}
