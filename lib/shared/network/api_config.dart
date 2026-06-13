/// Base URL for the Munch Go API.
///
/// - iOS Simulator: `http://127.0.0.1:8080`
/// - Physical device: Mac LAN IP, e.g. `http://192.168.1.10:8080`
abstract class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'MUNCH_API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8080',
  );
}
