import 'package:geolocator/geolocator.dart';

class LocationUtils {
  /// Get current location using GPS
  static Future<Position?> getCurrentLocation() async {
    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return null;
      }

      // Check location permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return null;
      }

      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      return position;
    } catch (e) {
      return null;
    }
  }
  
  /// Get location from coordinates
  static Future<String?> getLocationName(double latitude, double longitude) async {
    try {
      // Note: This would require additional setup for reverse geocoding
      // For now, return a simple string representation
      return 'Lat: ${latitude.toStringAsFixed(4)}, Lon: ${longitude.toStringAsFixed(4)}';
    } catch (e) {
      return null;
    }
  }
  
  /// Validate coordinates
  static bool isValidCoordinates(double latitude, double longitude) {
    return latitude >= -90 && latitude <= 90 && 
           longitude >= -180 && longitude <= 180;
  }
  
  /// Get distance between two coordinates (in kilometers)
  static double getDistance(
    double lat1, double lon1, 
    double lat2, double lon2
  ) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2) / 1000;
  }
  
  /// Check if location is within reasonable bounds for prayer calculations
  static bool isLocationValidForPrayerTimes(double latitude, double longitude) {
    // Check if coordinates are within reasonable bounds
    if (!isValidCoordinates(latitude, longitude)) {
      return false;
    }
    
    // Additional checks for extreme locations
    if (latitude.abs() > 85) {
      return false; // Too close to poles
    }
    
    return true;
  }
}
