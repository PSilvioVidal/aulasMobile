class AppConfig {
  // Em dev: usa localhost. Em build de produção, passe via --dart-define=API_URL=https://...
  static const api = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://localhost:8090',
  );
}
