import 'app_environment.dart';

/// Centralized application configuration holding environment information.
class AppConfig {
  final AppEnvironment environment;
  final String appName;

  const AppConfig({required this.environment, required this.appName});

  static AppConfig _current = const AppConfig(
    environment: AppEnvironment.prod,
    appName: 'Idiomer',
  );

  /// The currently active application configuration.
  static AppConfig get current => _current;

  /// Initializes the global application configuration.
  static void initialize(AppConfig config) {
    _current = config;
  }

  /// Convenience getters for active environment checks.
  static AppEnvironment get currentEnvironment => _current.environment;
  static bool get isDev => _current.environment.isDev;
  static bool get isProd => _current.environment.isProd;
}
