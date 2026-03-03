/// Profesyonel tema sistemi — Antigravity + Moleskine hissi.
/// Açık tema: Kağıt/defter tonları.
/// Koyu tema: Antigravity derin gri/siyah, mor/eflatun vurgu (#7C3AED).
/// Sayfa arka planı: 5 farklı kağıt teması.
library;

import 'package:flutter/material.dart';

/// Sayfa arka plan temaları
enum PageTheme {
  kraftKagit,   // 🏫 Kraft Kağıt — Kahverengi defter
  kremKagit,    // 📒 Krem Kağıt  — Klasik Moleskine
  beyazKagit,   // ⬜ Beyaz Kağıt — Saf beyaz
  kotuKagit,    // 🖤 Koyu Kağıt  — Koyu tema için
  pastelPembe,  // 🌸 Pastel Pembe — Güzel tonlar
}

extension PageThemeExtension on PageTheme {
  String get displayName {
    switch (this) {
      case PageTheme.kraftKagit:  return '🏫 Kraft Kağıt';
      case PageTheme.kremKagit:   return '📒 Krem Kağıt';
      case PageTheme.beyazKagit:  return '⬜ Beyaz Kağıt';
      case PageTheme.kotuKagit:   return '🖤 Koyu Kağıt';
      case PageTheme.pastelPembe: return '🌸 Pastel Pembe';
    }
  }

  Color get backgroundColor {
    switch (this) {
      case PageTheme.kraftKagit:  return const Color(0xFFD4A96A);
      case PageTheme.kremKagit:   return const Color(0xFFF3EFE9);
      case PageTheme.beyazKagit:  return const Color(0xFFFFFFFF);
      case PageTheme.kotuKagit:   return const Color(0xFF1E1E24);
      case PageTheme.pastelPembe: return const Color(0xFFFCEEF3);
    }
  }

  Color get lineColor {
    switch (this) {
      case PageTheme.kraftKagit:  return const Color(0xFFB8895A);
      case PageTheme.kremKagit:   return const Color(0xFFD5CDC2);
      case PageTheme.beyazKagit:  return const Color(0xFFDDE1E7);
      case PageTheme.kotuKagit:   return const Color(0xFF2A2A35);
      case PageTheme.pastelPembe: return const Color(0xFFF0CCDA);
    }
  }

  Color get textColor {
    switch (this) {
      case PageTheme.kraftKagit:  return const Color(0xFF3D2B1A);
      case PageTheme.kremKagit:   return const Color(0xFF1A1A1A);
      case PageTheme.beyazKagit:  return const Color(0xFF1A1A1A);
      case PageTheme.kotuKagit:   return const Color(0xFFE0E0E8);
      case PageTheme.pastelPembe: return const Color(0xFF4A1E33);
    }
  }
}

/// Uygulama renk paleti — Antigravity + Premium
class AppColors {
  AppColors._();

  // ─── Antigravity Koyu Tema Ana Renkleri ───
  static const Color agBackground = Color(0xFF0F0F11);    // Ana arka plan
  static const Color agSurface    = Color(0xFF1A1A1F);    // Surface/Menü
  static const Color agCard       = Color(0xFF1F1F26);    // Kartlar
  static const Color agBorder     = Color(0xFF2A2A35);    // Border/grid
  static const Color agAccent     = Color(0xFF7C3AED);    // Mor vurgu (primary)
  static const Color agAccentLight= Color(0xFF9D5CFE);    // Mor açık
  static const Color agAccentGlow = Color(0xFF7C3AED);    // Glow efekti için
  static const Color agGold       = Color(0xFFD4AF37);    // İkincil vurgu/gold

  // ─── Açık Tema (Paper/Kağıt) ───
  static const Color paperWhite   = Color(0xFFFAF9F6);
  static const Color paperCream   = Color(0xFFF3EFE9);
  static const Color paperGrid    = Color(0xFFE5DED5);
  static const Color accentPrimary= Color(0xFF6D28D9);    // Açık temada da mor
  static const Color accentDark   = Color(0xFF4C1D95);

  // ─── Metin ───
  static const Color textDark     = Color(0xFF1A1A1A);
  static const Color textMedium   = Color(0xFF5E656B);
  static const Color textLight    = Color(0xFF9E9E9E);

  // ─── Öncelik Renkleri (To-Do) ───
  static const Color priorityHigh   = Color(0xFFEF4444);   // Kırmızı
  static const Color priorityMedium = Color(0xFFF59E0B);   // Turuncu
  static const Color priorityLow    = Color(0xFF10B981);   // Yeşil

  // ─── Kategori Renkleri (Note/Todo) ───
  static const List<Color> categoryColors = [
    Color(0xFF7C3AED), // Mor
    Color(0xFF0EA5E9), // Mavi
    Color(0xFF10B981), // Yeşil
    Color(0xFFF59E0B), // Sarı
    Color(0xFFEF4444), // Kırmızı
    Color(0xFFEC4899), // Pembe
    Color(0xFF6366F1), // İndigo
    Color(0xFF14B8A6), // Teal
  ];

  // ─── Editor Renkleri ───
  static const List<Color> penColors = [
    Color(0xFF1A1A1A),
    Color(0xFF7C3AED), // Antigravity mor
    Color(0xFF0EA5E9), // Mavi
    Color(0xFF10B981), // Yeşil
    Color(0xFFEF4444), // Kırmızı
    Color(0xFFF59E0B), // Sarı
    Color(0xFFEC4899), // Pembe
    Color(0xFFD4AF37), // Altın
    Color(0xFF696969), // Gri
  ];

  static const List<Color> highlighterColors = [
    Color(0x80FFD700),
    Color(0x8098FB98),
    Color(0x80ADD8E6),
    Color(0x80FFB6C1),
    Color(0x80D3D3D3),
    Color(0x807C3AED), // Mor highlighter
  ];
}

/// Animasyon sabitleri
class AppAnimations {
  AppAnimations._();

  static const Duration fast     = Duration(milliseconds: 150);
  static const Duration normal   = Duration(milliseconds: 250);
  static const Duration slow     = Duration(milliseconds: 400);
  static const Duration verySlow = Duration(milliseconds: 600);

  static const Curve easeInOut   = Curves.easeInOut;
  static const Curve springy     = Curves.elasticOut;
  static const Curve smooth      = Curves.easeOutCubic;
  static const Curve bouncy      = Curves.bounceOut;
}

/// Uygulama teması — Açık ve Koyu mod yapılandırmaları.
class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme => _buildLightTheme();
  static ThemeData get darkTheme  => _buildDarkTheme();

  /// Açık tema — Soft kağıt hissi, mor vurgu
  static ThemeData _buildLightTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.accentPrimary,
        brightness: Brightness.light,
        primary: AppColors.accentPrimary,
        onPrimary: Colors.white,
        secondary: AppColors.accentDark,
        surface: AppColors.paperWhite,
        onSurface: AppColors.textDark,
      ),
      scaffoldBackgroundColor: AppColors.paperWhite,
      fontFamily: 'Segoe UI',
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.paperWhite,
        foregroundColor: AppColors.textDark,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: AppColors.textDark,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: AppColors.paperCream,
        selectedIconTheme: const IconThemeData(color: AppColors.accentPrimary),
        unselectedIconTheme: const IconThemeData(color: AppColors.textLight),
        indicatorColor: AppColors.accentPrimary.withValues(alpha: 0.1),
        selectedLabelTextStyle: const TextStyle(
          color: AppColors.accentPrimary,
          fontWeight: FontWeight.bold,
          fontSize: 11,
        ),
        unselectedLabelTextStyle: const TextStyle(
          color: AppColors.textLight,
          fontSize: 11,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.paperCream,
        selectedItemColor: AppColors.accentPrimary,
        unselectedItemColor: AppColors.textLight,
        elevation: 8,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: TextStyle(fontWeight: FontWeight.w600, fontSize: 11),
        unselectedLabelStyle: TextStyle(fontSize: 11),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.paperCream,
        indicatorColor: AppColors.accentPrimary.withValues(alpha: 0.12),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              color: AppColors.accentPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 11,
            );
          }
          return const TextStyle(color: AppColors.textLight, fontSize: 11);
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: AppColors.accentPrimary);
          }
          return const IconThemeData(color: AppColors.textLight);
        }),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 1,
        shadowColor: Colors.black.withValues(alpha: 0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.paperGrid, width: 1),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.accentPrimary,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: CircleBorder(),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.paperGrid,
        thickness: 1,
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: AppColors.textDark),
        bodyMedium: TextStyle(color: AppColors.textDark),
        titleLarge: TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w700),
      ),
    );
  }

  /// Koyu tema — Antigravity derin siyah, mor vurgu
  static ThemeData _buildDarkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.agAccent,
        brightness: Brightness.dark,
        primary: AppColors.agAccent,
        onPrimary: Colors.white,
        secondary: AppColors.agAccentLight,
        surface: AppColors.agSurface,
        onSurface: Colors.white.withValues(alpha: 0.90),
        surfaceContainerHighest: AppColors.agCard,
      ),
      scaffoldBackgroundColor: AppColors.agBackground,
      fontFamily: 'Segoe UI',
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.agBackground,
        foregroundColor: Colors.white.withValues(alpha: 0.90),
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: Colors.white.withValues(alpha: 0.95),
          fontSize: 18,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
        surfaceTintColor: Colors.transparent,
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: AppColors.agSurface,
        selectedIconTheme: const IconThemeData(color: AppColors.agAccentLight),
        unselectedIconTheme: IconThemeData(color: Colors.white.withValues(alpha: 0.35)),
        indicatorColor: AppColors.agAccent.withValues(alpha: 0.20),
        selectedLabelTextStyle: const TextStyle(
          color: AppColors.agAccentLight,
          fontWeight: FontWeight.bold,
          fontSize: 11,
        ),
        unselectedLabelTextStyle: TextStyle(
          color: Colors.white.withValues(alpha: 0.35),
          fontSize: 11,
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: AppColors.agSurface,
        selectedItemColor: AppColors.agAccentLight,
        unselectedItemColor: Colors.white.withValues(alpha: 0.35),
        elevation: 8,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 11),
        unselectedLabelStyle: const TextStyle(fontSize: 11),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.agSurface,
        indicatorColor: AppColors.agAccent.withValues(alpha: 0.25),
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              color: AppColors.agAccentLight,
              fontWeight: FontWeight.w600,
              fontSize: 11,
            );
          }
          return TextStyle(color: Colors.white.withValues(alpha: 0.35), fontSize: 11);
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: AppColors.agAccentLight);
          }
          return IconThemeData(color: Colors.white.withValues(alpha: 0.35));
        }),
      ),
      cardTheme: CardThemeData(
        color: AppColors.agCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: AppColors.agBorder, width: 1),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.agAccent,
        foregroundColor: Colors.white,
        elevation: 6,
        shape: CircleBorder(),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.agBorder,
        thickness: 1,
      ),
      textTheme: TextTheme(
        bodyLarge: TextStyle(color: Colors.white.withValues(alpha: 0.90)),
        bodyMedium: TextStyle(color: Colors.white.withValues(alpha: 0.90)),
        titleLarge: TextStyle(
          color: Colors.white.withValues(alpha: 0.95),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
