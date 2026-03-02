class AppConfig {
  const AppConfig._();

  // Override with: --dart-define=BASE_URL=https://teu-dominio
  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'https://nomel.wiredevelop.pt/api',
  );
}
