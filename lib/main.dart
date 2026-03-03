/// notnot — Ana giriş noktası.
/// Global hata yakalayıcı kurulur, Riverpod ProviderScope ile başlatılır.
/// intl paketinin Türkçe lokalizasyonu için initializeDateFormatting çağrılır.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:planner_app/app.dart';
import 'package:planner_app/core/error/error_handler.dart';

void main() async {
  // Widget binding'i başlat (async işlemler öncesinde gerekli)
  WidgetsFlutterBinding.ensureInitialized();

  // Türkçe tarih formatını hazırla
  await initializeDateFormatting('tr_TR', null);

  // Global hata yakalayıcıyı kur
  setupErrorHandling();

  // Uygulamayı başlat — ProviderScope ile Riverpod aktif
  runApp(
    const ProviderScope(
      child: PlannerApp(),
    ),
  );
}
