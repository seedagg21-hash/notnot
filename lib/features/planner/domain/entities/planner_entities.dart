/// Gelişmiş entity modelleri — Paper/GoodNotes tarzı tam özellikli.
/// Ek: Kağıt tipleri, şekil aracı, klasörler, yapışkan not, to-do.
library;

/// Görünüm tipi: günlük, haftalık veya aylık
enum ViewType { daily, weekly, monthly }

/// Araç tipi — genişletilmiş
enum ToolType {
  pen,          // Kalem
  pencil,       // Kurşun kalem (ince, gri ton)
  marker,       // Marker (kalın, yarı saydam)
  highlighter,  // Fosforlu kalem
  fountainPen,  // Dolma kalem (basınca duyarlı)
  eraser,       // Silgi
  lasso,        // Seçim aracı
  textBox,      // Metin kutusu
  sticker,      // Sticker
  shape,        // Şekil çizme
  ruler,        // Cetvel (düz çizgi)
}

/// Şekil tipleri
enum ShapeType { line, rectangle, circle, triangle, arrow }

/// Kağıt/şablon tipi — Paper tarzı çeşitler
enum PaperType {
  blank,        // Boş sayfa
  lined,        // Çizgili
  dotGrid,      // Noktalı grid
  squareGrid,   // Kareli
  cornell,      // Cornell not şablonu
  todoList,     // Yapılacaklar listesi
  meetingNotes, // Toplantı notları
  weeklyPlan,   // Haftalık plan
  dailyPlan,    // Günlük plan
}

/// Tek bir nokta — basınç ve zaman bilgisi ile
class DrawPoint {
  final double x;
  final double y;
  final double pressure;
  final int timestamp;

  const DrawPoint({
    required this.x,
    required this.y,
    this.pressure = 1.0,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
    'x': x, 'y': y, 'p': pressure, 't': timestamp,
  };

  factory DrawPoint.fromJson(Map<String, dynamic> json) => DrawPoint(
    x: (json['x'] as num).toDouble(),
    y: (json['y'] as num).toDouble(),
    pressure: (json['p'] as num?)?.toDouble() ?? 1.0,
    timestamp: (json['t'] as num?)?.toInt() ?? 0,
  );
}

/// Tek bir çizgi
class Stroke {
  final String id;
  final String pageId;
  final ToolType toolType;
  final int color;
  final double size;
  final double opacity;
  final List<DrawPoint> points;
  final ShapeType? shapeType; // Şekil aracı için

  const Stroke({
    required this.id,
    required this.pageId,
    required this.toolType,
    required this.color,
    required this.size,
    this.opacity = 1.0,
    required this.points,
    this.shapeType,
  });

  Stroke copyWith({
    String? id, String? pageId, ToolType? toolType,
    int? color, double? size, double? opacity,
    List<DrawPoint>? points, ShapeType? shapeType,
  }) => Stroke(
    id: id ?? this.id, pageId: pageId ?? this.pageId,
    toolType: toolType ?? this.toolType, color: color ?? this.color,
    size: size ?? this.size, opacity: opacity ?? this.opacity,
    points: points ?? this.points, shapeType: shapeType ?? this.shapeType,
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'pageId': pageId, 'toolType': toolType.name,
    'color': color, 'size': size, 'opacity': opacity,
    'points': points.map((p) => p.toJson()).toList(),
    if (shapeType != null) 'shapeType': shapeType!.name,
  };

  factory Stroke.fromJson(Map<String, dynamic> json) => Stroke(
    id: json['id'] as String,
    pageId: json['pageId'] as String,
    toolType: ToolType.values.firstWhere(
      (t) => t.name == json['toolType'],
      orElse: () => ToolType.pen,
    ),
    color: json['color'] as int,
    size: (json['size'] as num).toDouble(),
    opacity: (json['opacity'] as num?)?.toDouble() ?? 1.0,
    points: (json['points'] as List)
        .map((p) => DrawPoint.fromJson(p as Map<String, dynamic>))
        .toList(),
    shapeType: json['shapeType'] != null
        ? ShapeType.values.firstWhere(
            (s) => s.name == json['shapeType'],
            orElse: () => ShapeType.line,
          )
        : null,
  );
}

/// Metin kutusu
class TextItem {
  final String id;
  final String pageId;
  final double x;
  final double y;
  final double width;
  final double height;
  final String text;
  final double fontSize;
  final int color;
  final String fontFamily;
  final String textAlign;
  final bool bold;
  final bool italic;

  const TextItem({
    required this.id, required this.pageId,
    required this.x, required this.y,
    this.width = 200, this.height = 50,
    this.text = '', this.fontSize = 16,
    this.color = 0xFF2C3E50, this.fontFamily = 'Segoe UI',
    this.textAlign = 'left', this.bold = false, this.italic = false,
  });

  TextItem copyWith({
    String? id, String? pageId, double? x, double? y,
    double? width, double? height, String? text, double? fontSize,
    int? color, String? fontFamily, String? textAlign,
    bool? bold, bool? italic,
  }) => TextItem(
    id: id ?? this.id, pageId: pageId ?? this.pageId,
    x: x ?? this.x, y: y ?? this.y,
    width: width ?? this.width, height: height ?? this.height,
    text: text ?? this.text, fontSize: fontSize ?? this.fontSize,
    color: color ?? this.color, fontFamily: fontFamily ?? this.fontFamily,
    textAlign: textAlign ?? this.textAlign,
    bold: bold ?? this.bold, italic: italic ?? this.italic,
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'pageId': pageId, 'x': x, 'y': y,
    'w': width, 'h': height, 'text': text, 'fontSize': fontSize,
    'color': color, 'fontFamily': fontFamily, 'textAlign': textAlign,
    'bold': bold, 'italic': italic,
  };

  factory TextItem.fromJson(Map<String, dynamic> json) => TextItem(
    id: json['id'] as String, pageId: json['pageId'] as String,
    x: (json['x'] as num).toDouble(), y: (json['y'] as num).toDouble(),
    width: (json['w'] as num?)?.toDouble() ?? 200,
    height: (json['h'] as num?)?.toDouble() ?? 50,
    text: json['text'] as String? ?? '',
    fontSize: (json['fontSize'] as num?)?.toDouble() ?? 16,
    color: json['color'] as int? ?? 0xFF2C3E50,
    fontFamily: json['fontFamily'] as String? ?? 'Segoe UI',
    textAlign: json['textAlign'] as String? ?? 'left',
    bold: json['bold'] as bool? ?? false,
    italic: json['italic'] as bool? ?? false,
  );
}

/// Sticker öğesi
class StickerItem {
  final String id;
  final String pageId;
  final double x;
  final double y;
  final double width;
  final double height;
  final String? assetPath;
  final String? filePath;
  final double rotation;

  const StickerItem({
    required this.id, required this.pageId,
    required this.x, required this.y,
    this.width = 80, this.height = 80,
    this.assetPath, this.filePath, this.rotation = 0,
  });

  StickerItem copyWith({
    String? id, String? pageId, double? x, double? y,
    double? width, double? height, String? assetPath,
    String? filePath, double? rotation,
  }) => StickerItem(
    id: id ?? this.id, pageId: pageId ?? this.pageId,
    x: x ?? this.x, y: y ?? this.y,
    width: width ?? this.width, height: height ?? this.height,
    assetPath: assetPath ?? this.assetPath,
    filePath: filePath ?? this.filePath,
    rotation: rotation ?? this.rotation,
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'pageId': pageId, 'x': x, 'y': y,
    'w': width, 'h': height,
    if (assetPath != null) 'assetPath': assetPath,
    if (filePath != null) 'filePath': filePath,
    'rotation': rotation,
  };

  factory StickerItem.fromJson(Map<String, dynamic> json) => StickerItem(
    id: json['id'] as String, pageId: json['pageId'] as String,
    x: (json['x'] as num).toDouble(), y: (json['y'] as num).toDouble(),
    width: (json['w'] as num?)?.toDouble() ?? 80,
    height: (json['h'] as num?)?.toDouble() ?? 80,
    assetPath: json['assetPath'] as String?,
    filePath: json['filePath'] as String?,
    rotation: (json['rotation'] as num?)?.toDouble() ?? 0,
  );
}

/// Öncelik seviyeleri (bağımsız To-Do için)
enum TodoPriority { yuksek, orta, dusuk }

/// To-Do öğesi — genişletilmiş (canvas + bağımsız kullanım)
class TodoItem {
  final String id;
  final String pageId;     // canvas'ta kullanım için (standalone ise 'standalone')
  final double x;
  final double y;
  final String text;
  final bool isCompleted;
  // Bağımsız To-Do için ek alanlar
  final TodoPriority priority;
  final String category;
  final DateTime? dueDate;
  final bool isStandalone; // true → bağımsız listede, false → canvas içinde

  const TodoItem({
    required this.id,
    required this.pageId,
    required this.x,
    required this.y,
    this.text = '',
    this.isCompleted = false,
    this.priority = TodoPriority.orta,
    this.category = 'Genel',
    this.dueDate,
    this.isStandalone = false,
  });

  TodoItem copyWith({
    String? id, String? pageId, double? x, double? y,
    String? text, bool? isCompleted,
    TodoPriority? priority, String? category,
    DateTime? dueDate, bool? isStandalone,
  }) => TodoItem(
    id: id ?? this.id,
    pageId: pageId ?? this.pageId,
    x: x ?? this.x,
    y: y ?? this.y,
    text: text ?? this.text,
    isCompleted: isCompleted ?? this.isCompleted,
    priority: priority ?? this.priority,
    category: category ?? this.category,
    dueDate: dueDate ?? this.dueDate,
    isStandalone: isStandalone ?? this.isStandalone,
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'pageId': pageId, 'x': x, 'y': y,
    'text': text, 'done': isCompleted,
    'priority': priority.name,
    'category': category,
    if (dueDate != null) 'dueDate': dueDate!.toIso8601String(),
    'isStandalone': isStandalone,
  };

  factory TodoItem.fromJson(Map<String, dynamic> json) => TodoItem(
    id: json['id'] as String,
    pageId: json['pageId'] as String,
    x: (json['x'] as num?)?.toDouble() ?? 0,
    y: (json['y'] as num?)?.toDouble() ?? 0,
    text: json['text'] as String? ?? '',
    isCompleted: json['done'] as bool? ?? false,
    priority: TodoPriority.values.firstWhere(
      (p) => p.name == (json['priority'] as String?),
      orElse: () => TodoPriority.orta,
    ),
    category: json['category'] as String? ?? 'Genel',
    dueDate: json['dueDate'] != null
        ? DateTime.tryParse(json['dueDate'] as String)
        : null,
    isStandalone: json['isStandalone'] as bool? ?? false,
  );
}

/// Bağımsız Not öğesi
class NoteItem {
  final String id;
  final String title;
  final String content;
  final String category;
  final int colorIndex;   // AppColors.categoryColors[colorIndex]
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<String> imagePaths; // fotoğraf dosya yolları
  final String notebookId;       // Bağlı olduğu defter ID'si ('default' = genel)

  const NoteItem({
    required this.id,
    this.title = '',
    this.content = '',
    this.category = 'Genel',
    this.colorIndex = 0,
    required this.createdAt,
    required this.updatedAt,
    this.imagePaths = const [],
    this.notebookId = 'default',
  });

  NoteItem copyWith({
    String? id, String? title, String? content,
    String? category, int? colorIndex,
    DateTime? createdAt, DateTime? updatedAt,
    List<String>? imagePaths, String? notebookId,
  }) => NoteItem(
    id: id ?? this.id,
    title: title ?? this.title,
    content: content ?? this.content,
    category: category ?? this.category,
    colorIndex: colorIndex ?? this.colorIndex,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    imagePaths: imagePaths ?? this.imagePaths,
    notebookId: notebookId ?? this.notebookId,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'content': content,
    'category': category,
    'colorIndex': colorIndex,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
    'imagePaths': imagePaths,
    'notebookId': notebookId,
  };

  factory NoteItem.fromJson(Map<String, dynamic> json) => NoteItem(
    id: json['id'] as String,
    title: json['title'] as String? ?? '',
    content: json['content'] as String? ?? '',
    category: json['category'] as String? ?? 'Genel',
    colorIndex: json['colorIndex'] as int? ?? 0,
    createdAt: DateTime.parse(json['createdAt'] as String),
    updatedAt: DateTime.parse(json['updatedAt'] as String),
    imagePaths: (json['imagePaths'] as List?)?.cast<String>() ?? [],
    notebookId: json['notebookId'] as String? ?? 'default',
  );

  String get preview {
    if (content.isEmpty) return 'Boş not...';
    return content.length > 80 ? '${content.substring(0, 80)}...' : content;
  }
}

/// Ajanda sayfası — tam gelişmiş
class PlannerPage {
  final String id;
  final String dateKey;
  final ViewType viewType;
  final PaperType paperType;
  final String? folderId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<Stroke> strokes;
  final List<TextItem> textItems;
  final List<StickerItem> stickers;
  final List<TodoItem> todoItems;

  const PlannerPage({
    required this.id, required this.dateKey, required this.viewType,
    this.paperType = PaperType.lined, this.folderId,
    required this.createdAt, required this.updatedAt,
    this.strokes = const [], this.textItems = const [],
    this.stickers = const [], this.todoItems = const [],
  });

  PlannerPage copyWith({
    String? id, String? dateKey, ViewType? viewType,
    PaperType? paperType, String? folderId,
    DateTime? createdAt, DateTime? updatedAt,
    List<Stroke>? strokes, List<TextItem>? textItems,
    List<StickerItem>? stickers, List<TodoItem>? todoItems,
  }) => PlannerPage(
    id: id ?? this.id, dateKey: dateKey ?? this.dateKey,
    viewType: viewType ?? this.viewType,
    paperType: paperType ?? this.paperType,
    folderId: folderId ?? this.folderId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    strokes: strokes ?? this.strokes,
    textItems: textItems ?? this.textItems,
    stickers: stickers ?? this.stickers,
    todoItems: todoItems ?? this.todoItems,
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'dateKey': dateKey, 'viewType': viewType.name,
    'paperType': paperType.name,
    if (folderId != null) 'folderId': folderId,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
    'strokes': strokes.map((s) => s.toJson()).toList(),
    'textItems': textItems.map((t) => t.toJson()).toList(),
    'stickers': stickers.map((s) => s.toJson()).toList(),
    'todoItems': todoItems.map((t) => t.toJson()).toList(),
  };

  factory PlannerPage.fromJson(Map<String, dynamic> json) => PlannerPage(
    id: json['id'] as String,
    dateKey: json['dateKey'] as String,
    viewType: ViewType.values.firstWhere(
      (v) => v.name == json['viewType'], orElse: () => ViewType.daily,
    ),
    paperType: PaperType.values.firstWhere(
      (p) => p.name == (json['paperType'] ?? 'lined'),
      orElse: () => PaperType.lined,
    ),
    folderId: json['folderId'] as String?,
    createdAt: DateTime.parse(json['createdAt'] as String),
    updatedAt: DateTime.parse(json['updatedAt'] as String),
    strokes: (json['strokes'] as List?)
        ?.map((s) => Stroke.fromJson(s as Map<String, dynamic>))
        .toList() ?? [],
    textItems: (json['textItems'] as List?)
        ?.map((t) => TextItem.fromJson(t as Map<String, dynamic>))
        .toList() ?? [],
    stickers: (json['stickers'] as List?)
        ?.map((s) => StickerItem.fromJson(s as Map<String, dynamic>))
        .toList() ?? [],
    todoItems: (json['todoItems'] as List?)
        ?.map((t) => TodoItem.fromJson(t as Map<String, dynamic>))
        .toList() ?? [],
  );
}
