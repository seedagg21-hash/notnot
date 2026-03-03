/// Notebook (Defter) varlık modeli — Birden fazla defter desteği.
/// Not Defteri, Ajanda veya Scrapbook olarak kullanılabilir.
library;

enum NotebookType {
  notebook,   // Not defteri
  planner,    // Ajanda
  scrapbook,  // Scrapbook / Kolaj
}

extension NotebookTypeExt on NotebookType {
  String get label {
    switch (this) {
      case NotebookType.notebook:  return 'Not Defteri';
      case NotebookType.planner:   return 'Ajanda';
      case NotebookType.scrapbook: return 'Scrapbook';
    }
  }

  String get emoji {
    switch (this) {
      case NotebookType.notebook:  return '📔';
      case NotebookType.planner:   return '📅';
      case NotebookType.scrapbook: return '🎨';
    }
  }

  String get description {
    switch (this) {
      case NotebookType.notebook:
        return 'Ders notu, günlük, düşünceler...';
      case NotebookType.planner:
        return 'Günlük, haftalık, aylık planlama';
      case NotebookType.scrapbook:
        return 'Fotoğraf kolaj, sticker, dekorasyon';
    }
  }
}

/// Defter modeli — Birden fazla defter desteği
class Notebook {
  final String id;
  final String title;
  final NotebookType type;
  final int coverColorIndex; // 0-11 kapak rengi
  final String? coverEmoji;  // isteğe bağlı kapak emojisi
  final DateTime createdAt;
  final DateTime updatedAt;
  final int pageCount;       // Hesaplanan sayfa sayısı

  const Notebook({
    required this.id,
    required this.title,
    required this.type,
    this.coverColorIndex = 0,
    this.coverEmoji,
    required this.createdAt,
    required this.updatedAt,
    this.pageCount = 0,
  });

  Notebook copyWith({
    String? id,
    String? title,
    NotebookType? type,
    int? coverColorIndex,
    String? coverEmoji,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? pageCount,
  }) => Notebook(
    id: id ?? this.id,
    title: title ?? this.title,
    type: type ?? this.type,
    coverColorIndex: coverColorIndex ?? this.coverColorIndex,
    coverEmoji: coverEmoji ?? this.coverEmoji,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    pageCount: pageCount ?? this.pageCount,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'type': type.name,
    'coverColorIndex': coverColorIndex,
    if (coverEmoji != null) 'coverEmoji': coverEmoji,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
    'pageCount': pageCount,
  };

  factory Notebook.fromJson(Map<String, dynamic> json) => Notebook(
    id: json['id'] as String,
    title: json['title'] as String? ?? 'Defterim',
    type: NotebookType.values.firstWhere(
      (t) => t.name == (json['type'] as String?),
      orElse: () => NotebookType.notebook,
    ),
    coverColorIndex: json['coverColorIndex'] as int? ?? 0,
    coverEmoji: json['coverEmoji'] as String?,
    createdAt: DateTime.parse(json['createdAt'] as String),
    updatedAt: DateTime.parse(json['updatedAt'] as String),
    pageCount: json['pageCount'] as int? ?? 0,
  );
}

/// Scrapbook öğesi — Fotoğraf kolaj & collage
class ScrapItem {
  final String id;
  final String notebookId;
  final String title;
  final List<String> imagePaths;  // Fotoğraf yolları
  final int backgroundColorIndex; // Arka plan rengi
  final DateTime createdAt;

  const ScrapItem({
    required this.id,
    required this.notebookId,
    required this.title,
    this.imagePaths = const [],
    this.backgroundColorIndex = 0,
    required this.createdAt,
  });

  ScrapItem copyWith({
    String? id,
    String? notebookId,
    String? title,
    List<String>? imagePaths,
    int? backgroundColorIndex,
    DateTime? createdAt,
  }) => ScrapItem(
    id: id ?? this.id,
    notebookId: notebookId ?? this.notebookId,
    title: title ?? this.title,
    imagePaths: imagePaths ?? this.imagePaths,
    backgroundColorIndex: backgroundColorIndex ?? this.backgroundColorIndex,
    createdAt: createdAt ?? this.createdAt,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'notebookId': notebookId,
    'title': title,
    'imagePaths': imagePaths,
    'backgroundColorIndex': backgroundColorIndex,
    'createdAt': createdAt.toIso8601String(),
  };

  factory ScrapItem.fromJson(Map<String, dynamic> json) => ScrapItem(
    id: json['id'] as String,
    notebookId: json['notebookId'] as String,
    title: json['title'] as String? ?? '',
    imagePaths: (json['imagePaths'] as List?)?.cast<String>() ?? [],
    backgroundColorIndex: json['backgroundColorIndex'] as int? ?? 0,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}
