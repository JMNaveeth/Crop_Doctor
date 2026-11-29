import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:permission_handler/permission_handler.dart';

enum LocationFetchStatus {
  success,
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  failed,
}

class UserLocationResult {
  final LocationFetchStatus status;
  final double? latitude;
  final double? longitude;
  final String placeName;
  final bool isGps;
  final String? errorMessage;

  const UserLocationResult({
    required this.status,
    this.latitude,
    this.longitude,
    this.placeName = 'My Location',
    this.isGps = false,
    this.errorMessage,
  });
}

class LocationService {
  static const MethodChannel _channel = MethodChannel('com.example.crop_doctor/location');

  static Future<void> openLocationSettings() async {
    if (!kIsWeb && Platform.isAndroid) {
      try {
        await _channel.invokeMethod('openLocationSettings');
        return;
      } catch (_) {}
    }
    await openAppSettings();
  }

  static Future<void> openPermissionSettings() async {
    await openAppSettings();
  }

  /// Fetches real current device coordinates (Android GPS) or IP location (Desktop/Web)
  /// along with a reverse-geocoded town/city label.
  static Future<UserLocationResult> getCurrentLocation() async {
    if (!kIsWeb && Platform.isAndroid) {
      return _getAndroidGpsLocation();
    }
    return _getIpBasedLocation();
  }

  static Future<UserLocationResult> _getAndroidGpsLocation() async {
    try {
      final bool enabled = await _channel.invokeMethod<bool>('isLocationEnabled') ?? false;
      if (!enabled) {
        return const UserLocationResult(
          status: LocationFetchStatus.serviceDisabled,
          errorMessage: 'Location / GPS is turned off on your device.',
        );
      }

      var status = await Permission.locationWhenInUse.status;
      if (!status.isGranted) {
        status = await Permission.locationWhenInUse.request();
      }

      if (status.isPermanentlyDenied) {
        return const UserLocationResult(
          status: LocationFetchStatus.permissionDeniedForever,
          errorMessage: 'Location permission is permanently denied in App Settings.',
        );
      }
      if (!status.isGranted) {
        return const UserLocationResult(
          status: LocationFetchStatus.permissionDenied,
          errorMessage: 'Location permission is required to read your current coordinates.',
        );
      }

      final dynamic rawLoc = await _channel.invokeMethod('getCurrentLocation');
      if (rawLoc is Map) {
        final lat = (rawLoc['lat'] as num?)?.toDouble();
        final lon = (rawLoc['lon'] as num?)?.toDouble();
        if (lat != null && lon != null) {
          final place = await reverseGeocodeName(lat, lon);
          return UserLocationResult(
            status: LocationFetchStatus.success,
            latitude: lat,
            longitude: lon,
            placeName: place,
            isGps: true,
          );
        }
      }

      return const UserLocationResult(
        status: LocationFetchStatus.failed,
        errorMessage: 'Could not obtain a valid GPS fix.',
      );
    } on PlatformException catch (e) {
      if (e.code == 'LOCATION_DISABLED') {
        return const UserLocationResult(
          status: LocationFetchStatus.serviceDisabled,
          errorMessage: 'Location / GPS is turned off on your device.',
        );
      }
      if (e.code == 'PERMISSION_DENIED') {
        return const UserLocationResult(
          status: LocationFetchStatus.permissionDenied,
          errorMessage: 'Location permission was denied.',
        );
      }
      return UserLocationResult(
        status: LocationFetchStatus.failed,
        errorMessage: e.message ?? 'Unable to acquire device GPS location.',
      );
    } catch (e) {
      return UserLocationResult(
        status: LocationFetchStatus.failed,
        errorMessage: 'Location error: $e',
      );
    }
  }

  /// Reverse-geocodes exact (lat, lon) to a human-readable town/city via BigDataCloud free client API.
  static Future<String> reverseGeocodeName(double lat, double lon) async {
    try {
      final uri = Uri.parse(
        'https://api.bigdatacloud.net/data/reverse-geocode-client'
        '?latitude=$lat&longitude=$lon&localityLanguage=en',
      );
      final resp = await http.get(uri).timeout(const Duration(seconds: 4));
      if (resp.statusCode == 200) {
        final decoded = json.decode(resp.body);
        if (decoded is Map) {
          final locality = decoded['locality']?.toString().trim() ?? '';
          final city = decoded['city']?.toString().trim() ?? '';
          final sub = decoded['principalSubdivision']?.toString().trim() ?? '';
          if (locality.isNotEmpty) return locality;
          if (city.isNotEmpty) return city;
          if (sub.isNotEmpty) return sub;
        }
      }
    } catch (_) {}
    return 'My Location';
  }

  static Future<UserLocationResult> _getIpBasedLocation() async {
    // Primary free HTTPS IP geolocation (no key needed)
    try {
      final resp = await http
          .get(Uri.parse('https://get.geojs.io/v1/ip/geo.json'))
          .timeout(const Duration(seconds: 5));
      if (resp.statusCode == 200) {
        final data = json.decode(resp.body);
        if (data is Map) {
          final lat = double.tryParse(data['latitude']?.toString() ?? '');
          final lon = double.tryParse(data['longitude']?.toString() ?? '');
          final city = data['city']?.toString().trim();
          final region = data['region']?.toString().trim();
          if (lat != null && lon != null) {
            final label = (city != null && city.isNotEmpty)
                ? city
                : ((region != null && region.isNotEmpty) ? region : 'Current Location');
            return UserLocationResult(
              status: LocationFetchStatus.success,
              latitude: lat,
              longitude: lon,
              placeName: label,
              isGps: false,
            );
          }
        }
      }
    } catch (_) {}

    // Secondary HTTPS fallback
    try {
      final resp = await http
          .get(Uri.parse('https://ipwho.is/'))
          .timeout(const Duration(seconds: 5));
      if (resp.statusCode == 200) {
        final data = json.decode(resp.body);
        if (data is Map && data['success'] == true) {
          final lat = (data['latitude'] as num?)?.toDouble();
          final lon = (data['longitude'] as num?)?.toDouble();
          final city = data['city']?.toString().trim();
          if (lat != null && lon != null) {
            return UserLocationResult(
              status: LocationFetchStatus.success,
              latitude: lat,
              longitude: lon,
              placeName: (city != null && city.isNotEmpty) ? city : 'Current Location',
              isGps: false,
            );
          }
        }
      }
    } catch (_) {}

    return const UserLocationResult(
      status: LocationFetchStatus.failed,
      errorMessage: 'Unable to detect current location. Check your internet connection.',
    );
  }
}
