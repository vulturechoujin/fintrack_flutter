class AppConfig {
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://fintrackflutter-production.up.railway.app',
  );
  static const webSocketBaseUrl = String.fromEnvironment(
    'WEBSOCKET_BASE_URL',
    defaultValue: 'wss://fintrackflutter-production.up.railway.app/ws',
  );

  static const isTesting = bool.fromEnvironment(
    'IS_TESTING',
    defaultValue: true,
  );
}
