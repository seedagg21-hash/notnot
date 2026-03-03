/// Tarih ile ilgili yardımcı fonksiyonlar.
/// Ajanda uygulaması için tarih hesaplamaları burada.
library;

import 'package:intl/intl.dart';

/// Tarih yardımcıları
class DateUtils2 {
  DateUtils2._();

  /// Bugünün tarihini saat bilgisi olmadan döndür (YYYY-MM-DD normalize)
  static DateTime today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  /// Tarihi 'YYYY-MM-DD' formatında string'e çevir
  static String toKey(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  /// 'YYYY-MM-DD' string'den DateTime'a çevir
  static DateTime fromKey(String key) {
    return DateFormat('yyyy-MM-dd').parse(key);
  }

  /// Görüntüleme formatı: "3 Mart 2026, Salı"
  static String toDisplay(DateTime date) {
    return DateFormat('d MMMM yyyy, EEEE', 'tr_TR').format(date);
  }

  /// Kısa görüntüleme: "3 Mar"
  static String toShort(DateTime date) {
    return DateFormat('d MMM', 'tr_TR').format(date);
  }

  /// Ay-Yıl: "Mart 2026"
  static String toMonthYear(DateTime date) {
    return DateFormat('MMMM yyyy', 'tr_TR').format(date);
  }

  /// Haftanın başlangıç günü (Pazartesi)
  static DateTime startOfWeek(DateTime date) {
    final weekday = date.weekday; // 1=Pazartesi, 7=Pazar
    return DateTime(date.year, date.month, date.day - (weekday - 1));
  }

  /// Haftanın bitiş günü (Pazar)
  static DateTime endOfWeek(DateTime date) {
    final start = startOfWeek(date);
    return start.add(const Duration(days: 6));
  }

  /// Ayın ilk günü
  static DateTime startOfMonth(DateTime date) {
    return DateTime(date.year, date.month, 1);
  }

  /// Ayın son günü
  static DateTime endOfMonth(DateTime date) {
    return DateTime(date.year, date.month + 1, 0);
  }

  /// İki tarih aynı gün mü?
  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  /// Haftanın günleri (Pazartesi'den Pazar'a)
  static List<DateTime> weekDays(DateTime date) {
    final start = startOfWeek(date);
    return List.generate(7, (i) => start.add(Duration(days: i)));
  }

  /// Ayın tüm günleri (takvim görünümü için, önceki/sonraki aydan taşan günler dahil)
  static List<DateTime> calendarDays(DateTime date) {
    final first = startOfMonth(date);

    // Takvim haftanın Pazartesi'sinden başlar
    final startDate = startOfWeek(first);
    // 6 hafta göster (42 gün) — tutarlı grid
    return List.generate(42, (i) => startDate.add(Duration(days: i)));
  }
}
