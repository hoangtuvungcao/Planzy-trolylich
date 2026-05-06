class AppConfig {
  const AppConfig._();

  static const String baseUrl = String.fromEnvironment(
    'APP_BASE_URL',
    defaultValue: 'https://api.example.com',
  );

  static const bool useMock = bool.fromEnvironment(
    'APP_USE_MOCK',
    defaultValue: true,
  );
}
