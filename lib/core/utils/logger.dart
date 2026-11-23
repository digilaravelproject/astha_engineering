import 'dart:developer' as dev;

class AppLogger {
  AppLogger._();

  static void info(String message, [String? tag]) {
    dev.log('ℹ️ [INFO] ${tag != null ? "[$tag] " : ""}$message');
  }

  static void success(String message, [String? tag]) {
    dev.log('✅ [SUCCESS] ${tag != null ? "[$tag] " : ""}$message');
  }

  static void warning(String message, [String? tag]) {
    dev.log('⚠️ [WARNING] ${tag != null ? "[$tag] " : ""}$message');
  }

  static void error(String message, [Object? error, StackTrace? stackTrace, String? tag]) {
    dev.log(
      '❌ [ERROR] ${tag != null ? "[$tag] " : ""}$message',
      error: error,
      stackTrace: stackTrace,
    );
  }
}
