import 'dart:developer' as developer;

/// Wraps `dart:developer.log` so the project can ban `print` via lint and
/// still emit debug output. Use the `name` parameter to scope by subsystem
/// (e.g. `'BoardLogic'`, `'AdService'`).
void logMessage(String message, {String name = 'app', Object? error}) {
  developer.log(message, name: name, error: error);
}
