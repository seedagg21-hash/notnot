/// Uygulama genelinde kullanılan sabit değerler.
/// Boyutlar, padding, animasyon süreleri, kategoriler vb.
library;

/// Canvas ve editor sabitleri
class EditorConstants {
  EditorConstants._();

  static const double defaultPenSize = 3.0;
  static const double defaultHighlighterSize = 20.0;
  static const double defaultEraserSize = 30.0;
  static const double minZoom = 0.3;
  static const double maxZoom = 5.0;
  static const double pageWidth = 1080;
  static const double pageHeight = 1527;
  static const int smoothingWindow = 3;
  static const int maxUndoSteps = 50;
}

/// Uygulama genel sabitleri
class AppConstants {
  AppConstants._();

  static const String appName = 'notnot';
  static const double tabletBreakpoint  = 720;
  static const double desktopBreakpoint = 1200;
  static const String dateFormat        = 'yyyy-MM-dd';
  static const String displayDateFormat = 'd MMMM yyyy, EEEE';
  static const String dataFileName      = 'planner_data.json';

  // ─── Animasyon süreleri (ms) ───
  static const int animFast     = 150;
  static const int animNormal   = 250;
  static const int animSlow     = 400;
  static const int animVerySlow = 600;

  // ─── To-Do Kategorileri ───
  static const List<String> todoCategories = [
    'Genel',
    'İş',
    'Kişisel',
    'Alışveriş',
    'Sağlık',
    'Eğitim',
    'Aile',
    'Finans',
  ];

  // ─── Not Kategorileri ───
  static const List<String> noteCategories = [
    'Genel',
    'Ders Notu',
    'Günlük',
    'İş',
    'Kişisel',
    'Fikir',
    'Alıntı',
    'Yapılacak',
    'Önemli',
  ];

  // ─── Öncelik seviyeleri ───
  static const List<String> priorities = ['Yüksek', 'Orta', 'Düşük'];
}
