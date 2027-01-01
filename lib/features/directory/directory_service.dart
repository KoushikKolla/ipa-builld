import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/network/api_client.dart';

class DirectoryService {
  final ApiClient _api = ApiClient.instance;

  Future<List<Map<String, dynamic>>> fetchHospitals({String? city, bool instantVideoOnly = false}) async {
    final res = await _api.get(
      '/hospitals/v2/directory',
      query: {
        'limit': 100,
        'verifiedOnly': instantVideoOnly,
        if (instantVideoOnly) 'instantVideoCall': 'Y',
        if (!instantVideoOnly && city != null && city.trim().isNotEmpty) 'city': city.trim(),
      },
    );
    return _toMapList(res);
  }

  Future<List<Map<String, dynamic>>> fetchDoctors({
    String? city,
    String? specialty,
    bool instantVideoOnly = false,
  }) async {
    final res = await _api.get(
      '/doctors/published',
      query: {
        'limit': 100,
        'verifiedOnly': instantVideoOnly,
        if (instantVideoOnly) 'instantVideoCall': 'Y',
        if (specialty != null && specialty.trim().isNotEmpty) 'specialty': specialty.trim(),
        if (!instantVideoOnly && city != null && city.trim().isNotEmpty) 'city': city.trim(),
      },
    );
    return _toMapList(res);
  }

  Future<List<Map<String, dynamic>>> fetchServicesByType(String serviceType) async {
    final res = await _api.get(
      '/directory-services/published',
      query: {
        'serviceType': serviceType,
        'limit': 50,
        'verifiedOnly': false,
      },
    );
    return _toMapList(res);
  }

  Future<Map<String, dynamic>> submitConsultationBooking(Map<String, dynamic> payload) async {
    final res = await _api.post('/public/consultations', data: payload);
    if (res is Map) return Map<String, dynamic>.from(res);
    return const {};
  }

  Future<Map<String, dynamic>> submitYogaLead({
    required String name,
    required String mobileNumber,
  }) async {
    return submitConsultationBooking({
      'patientName': name.trim(),
      'mobileNumber': mobileNumber.trim(),
      'specialty': 'Yoga Classes',
      'hospitalName': 'Yoga & Holistic Wellness',
      'notes': 'Yoga Classes callback enquiry (Mobile App)',
    });
  }

  Future<void> submitLeadOrListing(Map<String, dynamic> payload) async {
    await _api.post('/public/consultations', data: {
      'patientName': (payload['name'] ?? payload['patientName'] ?? 'Service Lead').toString(),
      'mobileNumber': (payload['phone'] ?? payload['mobileNumber'] ?? '').toString(),
      'specialty': (payload['category'] ?? payload['serviceType'] ?? 'Directory Enquiry').toString(),
      'hospitalName': (payload['hospitalName'] ?? payload['city'] ?? 'HolistoPulse Mobile').toString(),
      'notes': (payload['notes'] ?? 'Mobile app service listing/enquiry').toString(),
    });
  }

  List<Map<String, dynamic>> _toMapList(dynamic res) {
    final list = res is List
        ? res
        : (res is Map && res['content'] is List ? res['content'] as List : const []);
    return list
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  static String displayName(Map<String, dynamic> item) {
    if ((item['doctorCode'] ?? '').toString().isNotEmpty) {
      return (item['fullName'] ?? item['name'] ?? item['hospitalName'] ?? item['doctorCode'] ?? '').toString().trim();
    }
    return (item['officialHospitalName'] ??
            item['hospitalName'] ??
            item['providerName'] ??
            item['shopName'] ??
            item['agencyName'] ??
            item['name'] ??
            item['fullName'] ??
            item['hospitalCode'] ??
            '')
        .toString()
        .trim();
  }

  static String displayPhone(Map<String, dynamic> item) {
    return (item['receptionContact24x7'] ??
            item['contactNumber'] ??
            item['phone'] ??
            item['whatsappHelpline'] ??
            '')
        .toString()
        .trim();
  }

  static String displayAddress(Map<String, dynamic> item) {
    final parts = <String>[
      (item['localityArea'] ?? item['area'] ?? '').toString().trim(),
      (item['city'] ?? '').toString().trim(),
    ].where((s) => s.isNotEmpty).toList();
    if (parts.isNotEmpty) return parts.join(', ');
    return (item['completeAddress'] ?? item['address'] ?? '').toString().trim();
  }

  static double? distanceKm(
    Map<String, dynamic> item,
    double? userLat,
    double? userLng,
  ) {
    if (userLat == null || userLng == null) return null;
    final lat = double.tryParse((item['latitude'] ?? item['lat'] ?? '').toString());
    final lng = double.tryParse((item['longitude'] ?? item['lng'] ?? '').toString());
    if (lat == null || lng == null) return null;
    final meters = Geolocator.distanceBetween(userLat, userLng, lat, lng);
    return meters / 1000.0;
  }

  static Future<bool> launchCall(String phone) async {
    final clean = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    if (clean.isEmpty) return false;
    final uri = Uri(scheme: 'tel', path: clean);
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  static Future<bool> launchDirections(Map<String, dynamic> item) async {
    final lat = (item['latitude'] ?? item['lat'] ?? '').toString().trim();
    final lng = (item['longitude'] ?? item['lng'] ?? '').toString().trim();
    final query = (lat.isNotEmpty && lng.isNotEmpty)
        ? '$lat,$lng'
        : [displayName(item), displayAddress(item)]
            .where((s) => s.isNotEmpty)
            .join(', ');
    if (query.isEmpty) return false;
    final uri = Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': query,
    });
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  static Future<bool> launchWhatsApp(String phone, String providerName) async {
    var digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length == 10) digits = '91$digits';
    if (digits.isEmpty) return false;
    final uri = Uri.https('wa.me', '/$digits', {
      'text': 'Hello $providerName, I found your listing on HolistoPulse.',
    });
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
