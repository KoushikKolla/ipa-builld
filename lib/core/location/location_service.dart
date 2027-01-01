import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';

class DetectedLocation {
  final double latitude;
  final double longitude;
  final String city;
  final String displayLabel;

  const DetectedLocation({
    required this.latitude,
    required this.longitude,
    required this.city,
    required this.displayLabel,
  });
}

class LocationService {
  static String _normalizeCity(String raw) {
    final c = raw.trim();
    if (c.toLowerCase() == 'bangalore') return 'Bengaluru';
    return c;
  }

  static Future<DetectedLocation> detectCurrentLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled. Please enable GPS.');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw Exception('Location permission denied.');
    }

    Position? pos;
    try {
      pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 10),
        ),
      );
    } catch (_) {
      pos = await Geolocator.getLastKnownPosition();
    }

    if (pos != null) {
      String city = '';
      String area = '';
      try {
        final res = await Dio().get<dynamic>(
          'https://nominatim.openstreetmap.org/reverse',
          queryParameters: {
            'format': 'json',
            'lat': pos.latitude,
            'lon': pos.longitude,
          },
          options: Options(headers: {'User-Agent': 'HolistoPulseMobile/1.0'}),
        );
        final data = res.data;
        if (data is Map && data['address'] is Map) {
          final addr = data['address'] as Map;
          city = _normalizeCity((addr['city'] ??
                  addr['town'] ??
                  addr['village'] ??
                  addr['city_district'] ??
                  addr['state_district'] ??
                  addr['municipality'] ??
                  '')
              .toString());
          area = (addr['suburb'] ?? addr['neighbourhood'] ?? addr['county'] ?? '').toString().trim();
        }
      } catch (_) {}

      final label = [area, city].where((s) => s.isNotEmpty).join(', ');
      return DetectedLocation(
        latitude: pos.latitude,
        longitude: pos.longitude,
        city: city,
        displayLabel: label.isNotEmpty
            ? label
            : '${pos.latitude.toStringAsFixed(3)}, ${pos.longitude.toStringAsFixed(3)}',
      );
    }

    // Fallback to IP-based location if GPS hardware returns null
    try {
      final ipRes = await Dio().get<dynamic>('https://ipapi.co/json/');
      if (ipRes.data is Map) {
        final d = ipRes.data as Map;
        final city = _normalizeCity((d['city'] ?? '').toString());
        final lat = double.tryParse((d['latitude'] ?? '').toString()) ?? 17.385;
        final lng = double.tryParse((d['longitude'] ?? '').toString()) ?? 78.4867;
        if (city.isNotEmpty) {
          return DetectedLocation(
            latitude: lat,
            longitude: lng,
            city: city,
            displayLabel: city,
          );
        }
      }
    } catch (_) {}

    throw Exception('Unable to acquire GPS fix. Please choose your city manually.');
  }
}
