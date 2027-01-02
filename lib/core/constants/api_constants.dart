class ApiConstants {
  /// Emulator Android. HP asli: --dart-define=API_URL=http://IP_LAPTOP:8000
  static const baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://127.0.0.1:8000',
  );
}
