import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

sealed class FixResult {
  const FixResult();
}

class FixOk extends FixResult {
  const FixOk({
    required this.lat,
    required this.lon,
    required this.city,
    required this.region,
    required this.country,
  });

  final double lat;
  final double lon;
  final String city;
  final String region;
  final String country;

  bool get named => city.isNotEmpty || region.isNotEmpty || country.isNotEmpty;
}

class FixFail extends FixResult {
  const FixFail(this.message);

  final String message;
}

abstract final class Locator {
  static const Duration _fixLimit = Duration(seconds: 15);
  static const Duration _nameLimit = Duration(seconds: 8);

  static Future<FixResult> read() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return const FixFail('Turn on location services, then try again.');
    }

    LocationPermission perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    if (perm == LocationPermission.deniedForever) {
      return const FixFail('Location is blocked for this app in Settings.');
    }
    if (perm == LocationPermission.denied) {
      return const FixFail('Location permission was declined.');
    }

    Position? pos;
    try {
      pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: _fixLimit,
        ),
      ).timeout(_fixLimit);
    } catch (_) {
      pos = await Geolocator.getLastKnownPosition();
    }
    if (pos == null) {
      return const FixFail('Could not read your location. Enter it below.');
    }

    Placemark? m;
    try {
      final List<Placemark> marks = await Geocoding()
          .placemarkFromCoordinates(pos.latitude, pos.longitude)
          .timeout(_nameLimit);
      if (marks.isNotEmpty) m = marks.first;
    } catch (_) {
      m = null;
    }

    return FixOk(
      lat: pos.latitude,
      lon: pos.longitude,
      city: m?.locality?.trim() ?? '',
      region: m?.administrativeArea?.trim() ?? '',
      country: m?.country?.trim() ?? '',
    );
  }
}
