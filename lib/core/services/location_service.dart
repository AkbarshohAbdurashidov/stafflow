import 'package:geolocator/geolocator.dart';

class LocationService {
  // Office location: 41.20366° N, 69.23773° E
  static const double officeLat = 41.20366;
  static const double officeLng = 69.23773;
  static const double geofenceRadius = 50;

  Future<Position> getCurrentPosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error('Location permissions are permanently denied.');
    }

    return await Geolocator.getCurrentPosition();
  }

  static const double officeAlt = 430.0; // Base altitude at ground level for the location
  static const double floorHeight = 3.5; // Average height of one floor in meters
  static const double targetFloor = 2.0; // Target floor number
  static const double targetAlt = officeAlt + (targetFloor * floorHeight); 
  static const double altitudeTolerance = 10.0; // Increased tolerance for GPS/Barometer variance on hardware

  bool isWithinOffice(Position position) {
    double distance = Geolocator.distanceBetween(
      position.latitude,
      position.longitude,
      officeLat,
      officeLng,
    );
    
    // Check horizontal distance
    bool isNear = distance <= geofenceRadius;
    
    // Check altitude
    // Note: Altitude accuracy on mobile can be ±10m or more without a barometer.
    // If altitude is 0 or -1, it means the sensor is unavailable or didn't provide it.
    bool correctFloor = true; 
    if (position.altitude != 0) {
      correctFloor = (position.altitude - targetAlt).abs() <= altitudeTolerance;
    }

    return isNear && correctFloor;
  }

  Stream<Position> getPositionStream() {
    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 5, // Update every 5 meters
    );
    return Geolocator.getPositionStream(locationSettings: locationSettings);
  }

  double getDistanceFromOffice(Position position) {
    return Geolocator.distanceBetween(
      position.latitude,
      position.longitude,
      officeLat,
      officeLng,
    );
  }
}
