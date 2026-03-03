/// Global hata yakalama ve loglama.
/// Uygulama genelinde yakalanmamış hataları loglar.
/// Gerçek projede Firebase Crashlytics vb. entegre edilebilir.
library;

import 'dart:developer' as dev;
import 'package:flutter/foundation.dart';

/// Basit loglama sınıfı
class AppLogger {
  AppLogger._();

  static void info(String message) {
    dev.log('ℹ️ $message', name: 'PlannerApp');
  }

  static void warning(String message) {
    dev.log('⚠️ $message', name: 'PlannerApp');
  }

  static void error(String message, [Object? error, StackTrace? stackTrace]) {
    dev.log('❌ $message', name: 'PlannerApp', error: error, stackTrace: stackTrace);
  }
}

/// Global hata yakalayıcı — main.dart'ta kullanılır
void setupErrorHandling() {
  // Flutter framework hataları
  FlutterError.onError = (FlutterErrorDetails details) {
    AppLogger.error(
      'Flutter hatası: ${details.exceptionAsString()}',
      details.exception,
      details.stack,
    );
    // Debug modda konsola da bas
    if (kDebugMode) {
      FlutterError.dumpErrorToConsole(details);
    }
  };

  // Dart async hataları (Zone dışında kalan)
  PlatformDispatcher.instance.onError = (error, stack) {
    AppLogger.error('Platform hatası', error, stack);
    return true;
  };
}
