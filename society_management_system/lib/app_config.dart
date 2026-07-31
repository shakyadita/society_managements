import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;

/// Single source of truth for the backend base URL.
///
/// Override at build/run time for physical devices or a non-default backend host:
///   flutter run --dart-define=API_HOST=192.168.1.5
///   flutter run --dart-define=API_HOST=192.168.1.5 --dart-define=API_PORT=5001
class AppConfig {
  AppConfig._();

  static const String _hostOverride = String.fromEnvironment('API_HOST');
  static const String _portOverride = String.fromEnvironment('API_PORT');

  static String get baseUrl => 'http://$_host:$_port/api';

  static String get _host {
    if (_hostOverride.isNotEmpty) return _hostOverride;
    // Android emulators route 10.0.2.2 to the host machine's localhost.
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return ' 192.168.1.11';
    }
    return 'localhost';
  }

  static String get _port => _portOverride.isNotEmpty ? _portOverride : '5001';
}
