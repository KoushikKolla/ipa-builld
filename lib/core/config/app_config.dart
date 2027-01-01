/// Central configuration for HolistoPulse Mobile (Android & iOS).
/// Defaults to the deployed VPS backend at https://holistopulse.com/api/v1.
/// Override at build time with: --dart-define=API_BASE_URL=https://...
class AppConfig {
  static const String appName = 'HolistoPulse';
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://dev.pulsesquare.tech/api/v1',
  );

  static const String tokenStorageKey = 'holistopulse_token';
  static const String userStorageKey = 'holistopulse_user';
}
