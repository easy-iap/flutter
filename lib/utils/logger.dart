import 'package:flutter/foundation.dart';

/// Log level for EasyIap.
enum IapLogLevel {
  /// No logging.
  none,

  /// Errors only.
  error,

  /// Errors and warnings.
  warning,

  /// Errors, warnings, and info.
  info,

  /// All logs including debug.
  debug,
}

/// Logger for EasyIap.
///
/// Enable logging during development:
///
/// ```dart
/// IapLogger.level = IapLogLevel.debug;
/// ```
class IapLogger {
  /// Current log level.
  static IapLogLevel level = kDebugMode ? IapLogLevel.info : IapLogLevel.none;

  /// Custom log handler (optional).
  static void Function(IapLogLevel level, String message, {Object? error})?
      customLogger;

  /// Log a debug message.
  static void debug(String message, {String? tag, Map<String, dynamic>? data}) {
    _log(IapLogLevel.debug, message, tag: tag, data: data);
  }

  /// Log an info message.
  static void info(String message, {String? tag, Map<String, dynamic>? data}) {
    _log(IapLogLevel.info, message, tag: tag, data: data);
  }

  /// Log a warning message.
  static void warning(String message,
      {String? tag, Map<String, dynamic>? data}) {
    _log(IapLogLevel.warning, message, tag: tag, data: data);
  }

  /// Log an error message.
  static void error(String message,
      {String? tag, Object? error, Map<String, dynamic>? data}) {
    _log(IapLogLevel.error, message, tag: tag, error: error, data: data);
  }

  static void _log(
    IapLogLevel logLevel,
    String message, {
    String? tag,
    Object? error,
    Map<String, dynamic>? data,
  }) {
    if (level.index < logLevel.index) return;

    final prefix = tag != null ? '[$tag] ' : '';
    final suffix = data != null ? ' $data' : '';
    final errorSuffix = error != null ? ' | Error: $error' : '';
    final fullMessage = '[EasyIap] $prefix$message$suffix$errorSuffix';

    if (customLogger != null) {
      customLogger!(logLevel, fullMessage, error: error);
      return;
    }

    switch (logLevel) {
      case IapLogLevel.error:
        debugPrint('❌ $fullMessage');
      case IapLogLevel.warning:
        debugPrint('⚠️ $fullMessage');
      case IapLogLevel.info:
        debugPrint('ℹ️ $fullMessage');
      case IapLogLevel.debug:
        debugPrint('🔍 $fullMessage');
      case IapLogLevel.none:
        break;
    }
  }
}
