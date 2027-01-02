import 'dart:convert';

import '../../core/config/app_config.dart';
import '../../core/network/api_client.dart';

class PublicAuthService {
  final ApiClient _api = ApiClient.instance;

  Future<Map<String, dynamic>> login({
    required String mobileNumber,
    required String password,
  }) async {
    final res = await _api.post(
      '/public-users/login',
      data: {
        'mobileNumber': mobileNumber.trim(),
        'password': password,
      },
    );
    return _persistSession(res);
  }

  Future<Map<String, dynamic>> resetPassword({
    required String mobileNumber,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final res = await _api.post(
      '/public-users/reset-password',
      data: {
        'mobileNumber': mobileNumber.trim(),
        'newPassword': newPassword,
        'confirmPassword': confirmPassword,
      },
    );
    return _persistSession(res);
  }

  Future<void> sendOtp({
    required String target,
    required String channel,
  }) async {
    await _api.post(
      '/public-users/send-otp',
      data: {
        'target': target.trim(),
        'channel': channel,
      },
    );
  }

  Future<String?> verifyOtp({
    required String target,
    required String otp,
    required String channel,
  }) async {
    final res = await _api.post(
      '/public-users/verify-otp',
      data: {
        'target': target.trim(),
        'otp': otp.trim(),
        'channel': channel,
      },
    );
    if (res is Map) {
      return (res['verificationToken'] ?? res['token'] ?? '').toString();
    }
    return null;
  }

  Future<Map<String, dynamic>> register({
    required String fullName,
    required String mobileNumber,
    required String email,
    required String password,
    required String confirmPassword,
    String? mobileOtpToken,
    String? emailOtpToken,
  }) async {
    final res = await _api.post(
      '/public-users/register',
      data: {
        'fullName': fullName.trim(),
        'mobileNumber': mobileNumber.trim(),
        'email': email.trim(),
        if (mobileOtpToken != null && mobileOtpToken.isNotEmpty)
          'mobileOtpToken': mobileOtpToken,
        if (emailOtpToken != null && emailOtpToken.isNotEmpty)
          'emailOtpToken': emailOtpToken,
        'password': password,
        'confirmPassword': confirmPassword,
        'termsAccepted': true,
      },
    );
    return _persistSession(res);
  }

  Future<Map<String, dynamic>> _persistSession(dynamic res) async {
    if (res is! Map) {
      throw Exception('Invalid authentication response from VPS.');
    }
    final map = Map<String, dynamic>.from(res);
    final token = (map['token'] ?? '').toString();
    if (token.isEmpty) {
      throw Exception('Authentication token missing in response.');
    }
    await _api.storage.write(key: AppConfig.tokenStorageKey, value: token);
    await _api.storage.write(key: AppConfig.userStorageKey, value: jsonEncode(map));
    return map;
  }

  Future<Map<String, dynamic>?> getCurrentUser() async {
    final token = await _api.storage.read(key: AppConfig.tokenStorageKey);
    if (token == null || token.isEmpty) return null;
    final raw = await _api.storage.read(key: AppConfig.userStorageKey);
    if (raw == null || raw.isEmpty) return {'fullName': 'Member'};
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<void> logout() async {
    await _api.storage.delete(key: AppConfig.tokenStorageKey);
    await _api.storage.delete(key: AppConfig.userStorageKey);
  }
}
