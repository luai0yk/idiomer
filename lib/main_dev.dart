import 'package:idiomer/core/config/app_config.dart';
import 'package:idiomer/core/config/app_environment.dart';

import 'bootstrap.dart';

export 'bootstrap.dart' show MyApp, resolveInitialLocation;

/// Development entry point.
Future<void> main() async {
  await bootstrap(
    const AppConfig(environment: AppEnvironment.dev, appName: 'Idiomer Dev'),
  );
}
