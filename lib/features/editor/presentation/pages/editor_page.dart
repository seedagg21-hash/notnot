/// Editör ana sayfası — Paper tarzı tam özellikli.
/// Gelişmiş kağıt arka planları, to-do, şekil seçici, renk paleti.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planner_app/core/constants/app_constants.dart';
import 'package:planner_app/core/theme/app_theme.dart';
import 'package:planner_app/features/editor/presentation/controllers/editor_controller.dart';
import 'package:planner_app/features/editor/presentation/widgets/drawing_canvas.dart';
import 'package:planner_app/features/editor/presentation/widgets/editor_toolbar.dart';
import 'package:planner_app/features/editor/presentation/widgets/sticker_picker.dart';
import 'package:planner_app/features/editor/presentation/widgets/text_item_widget.dart';
import 'package:planner_app/features/planner/domain/entities/planner_entities.dart';
import 'package:planner_app/features/planner/presentation/controllers/planner_providers.dart';
import 'package:planner_app/features/editor/presentation/widgets/export_helper.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

class EditorPage extends ConsumerStatefulWidget {
  final PlannerPage page;
  const EditorPage({super.key, required this.page});

  @override
  ConsumerState<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends ConsumerState<EditorPage> {
  late final EditorController _controller;
  final TransformationController _transformController = TransformationController();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = EditorController(widget.page);
  }

  @override
  void dispose() {
    _controller.dispose();
    _transformController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final updatedPage = _controller.getUpdatedPage();
    await ref.read(allPagesProvider.notifier).updatePage(updatedPage);
    _controller.markClean();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('💾 Kaydedildi!'), duration: Duration(seconds: 1), behavior: SnackBarBehavior.floating),
      );
    }
  }

  Future<bool> _onWillPop() async {
    if (_controller.state.isDirty) {
      final result = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Kaydedilmemiş değişiklikler'),
          content: const Text('Değişiklikleri kaydetmek ister misiniz?'),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Kaydetme')),
            FilledButton(onPressed: () async {
              await _save();
              if (ctx.mounted) Navigator.of(ctx).pop(true);
            }, child: const Text('Kaydet')),
          ],
        ),
      );
      return result ?? false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final isWide = screenWidth >= AppConstants.tabletBreakpoint;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        final shouldPop = await _onWillPop();
        if (shouldPop && mounted) {
          navigator.pop();
        }
      },
      child: KeyboardListener(
        focusNode: _focusNode,
        autofocus: true,
        onKeyEvent: _handleKeyEvent,
        child: Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          appBar: _buildAppBar(theme),
          body: Row(
            children: [
              if (isWide) EditorToolbar(
                currentTool: ref.watch(selectedToolProvider),
                onToolChanged: (tool) => ref.read(selectedToolProvider.notifier).state = tool,
                onAddText: _addTextItem,
                onAddSticker: _showStickerPicker,
                onAddTodo: _addTodoItem,
                isVertical: true,
              ),
              Expanded(child: _buildCanvasArea(theme, isWide)),
              if (isWide) _buildRightPanel(theme),
            ],
          ),
        ),
      ),
    );
  }

  AppBar _buildAppBar(ThemeData theme) {
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () async {
          final shouldPop = await _onWillPop();
          if (shouldPop && mounted) Navigator.of(context).pop();
        },
      ),
      title: Text(widget.page.dateKey, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
      actions: [
        ListenableBuilder(
          listenable: _controller,
          builder: (_, __) => IconButton(onPressed: _controller.canUndo ? () => _controller.undo() : null, icon: const Icon(Icons.undo), tooltip: 'Geri Al (Ctrl+Z)'),
        ),
        ListenableBuilder(
          listenable: _controller,
          builder: (_, __) => IconButton(onPressed: _controller.canRedo ? () => _controller.redo() : null, icon: const Icon(Icons.redo), tooltip: 'İleri Al (Ctrl+Y)'),
        ),
        // Özel Renk Seçici (Renk Çemberi) Tüm ekranlar için.
        IconButton(
          onPressed: _showColorPicker,
          icon: Icon(Icons.palette, color: Color(ref.watch(selectedColorProvider))),
          tooltip: 'Özel Renk Seç',
        ),
        IconButton(onPressed: _save, icon: const Icon(Icons.save_outlined), tooltip: 'Kaydet'),
        // Kağıt tipi değiştir
        PopupMenuButton<PaperType>(
          icon: const Icon(Icons.grid_on),
          tooltip: 'Kağıt Tipi',
          onSelected: _changePaperType,
          itemBuilder: (_) => [
            const PopupMenuItem(value: PaperType.blank, child: Text('📃 Boş Sayfa')),
            const PopupMenuItem(value: PaperType.lined, child: Text('📝 Çizgili')),
            const PopupMenuItem(value: PaperType.dotGrid, child: Text('⬭ Noktalı Grid')),
            const PopupMenuItem(value: PaperType.squareGrid, child: Text('▦ Kareli')),
            const PopupMenuItem(value: PaperType.cornell, child: Text('📋 Cornell Not')),
            const PopupMenuItem(value: PaperType.todoList, child: Text('✅ To-Do Listesi')),
            const PopupMenuItem(value: PaperType.meetingNotes, child: Text('🤝 Toplantı Notları')),
          ],
        ),
        PopupMenuButton<String>(
          icon: const Icon(Icons.file_download_outlined),
          tooltip: 'Dışa Aktar',
          onSelected: _export,
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'pdf', child: Text('📄 PDF')),
            const PopupMenuItem(value: 'png', child: Text('🖼️ PNG')),
          ],
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildCanvasArea(ThemeData theme, bool isWide) {
    return Stack(
      children: [
        InteractiveViewer(
          transformationController: _transformController,
          minScale: EditorConstants.minZoom,
          maxScale: EditorConstants.maxZoom,
          boundaryMargin: const EdgeInsets.all(200),
          panEnabled: ref.watch(selectedToolProvider) == ToolType.lasso,
          child: ListenableBuilder(
            listenable: _controller,
            builder: (context, _) {
              return SizedBox(
                width: EditorConstants.pageWidth,
                height: EditorConstants.pageHeight,
                child: Stack(
                  children: [
                    _TemplateBackground(paperType: _controller.state.page.paperType),
                    DrawingCanvas(
                      controller: _controller,
                      currentTool: ref.watch(selectedToolProvider),
                      currentColor: ref.watch(selectedColorProvider),
                      penSize: ref.watch(penSizeProvider),
                      highlighterSize: ref.watch(highlighterSizeProvider),
                      currentShape: ref.watch(selectedShapeProvider),
                    ),
                    ...(_controller.state.textItems.map((item) => TextItemWidget(
                      key: ValueKey(item.id), item: item,
                      onUpdate: (u) => _controller.updateTextItem(u),
                      onDelete: () => _controller.removeTextItem(item.id),
                    ))),
                    ...(_controller.state.stickers.map((s) => _StickerWidget(
                      key: ValueKey(s.id), sticker: s,
                      onUpdate: (u) => _controller.updateSticker(u),
                      onDelete: () => _controller.removeSticker(s.id),
                    ))),
                    ...(_controller.state.todoItems.map((t) => _TodoWidget(
                      key: ValueKey(t.id), item: t,
                      onToggle: () => _controller.toggleTodo(t.id),
                      onUpdate: (u) => _controller.updateTodo(u),
                      onDelete: () => _controller.removeTodo(t.id),
                    ))),
                  ],
                ),
              );
            },
          ),
        ),
        // Alt toolbar (telefon)
        if (!MediaQuery.of(context).size.width.isFinite ||
            MediaQuery.of(context).size.width < AppConstants.tabletBreakpoint)
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: EditorToolbar(
              currentTool: ref.watch(selectedToolProvider),
              onToolChanged: (tool) => ref.read(selectedToolProvider.notifier).state = tool,
              onAddText: _addTextItem,
              onAddSticker: _showStickerPicker,
              onAddTodo: _addTodoItem,
              isVertical: false,
            ),
          ),
        // Şekil seçici (şekil aracı seçiliyken)
        if (ref.watch(selectedToolProvider) == ToolType.shape)
          Positioned(
            bottom: 80, left: 16,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: ShapeType.values.map((shape) {
                    final isSelected = ref.watch(selectedShapeProvider) == shape;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: InkWell(
                        onTap: () => ref.read(selectedShapeProvider.notifier).state = shape,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isSelected ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.15) : null,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(_shapeIcon(shape), size: 22,
                            color: isSelected ? Theme.of(context).colorScheme.primary : null),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildRightPanel(ThemeData theme) {
    return Container(
      width: 56,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: theme.cardColor,
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(-2, 0))],
      ),
      child: SingleChildScrollView(
        child: Column(
          children: [
            const Text('Renk', style: TextStyle(fontSize: 9)),
            const SizedBox(height: 4),
            ...AppColors.penColors.map((color) {
              final isSelected = ref.watch(selectedColorProvider) == color.toARGB32();
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: InkWell(
                  onTap: () => ref.read(selectedColorProvider.notifier).state = color.toARGB32(),
                  child: Container(
                    width: 26, height: 26,
                    decoration: BoxDecoration(
                      color: color, shape: BoxShape.circle,
                      border: Border.all(color: isSelected ? theme.colorScheme.primary : Colors.transparent, width: 2),
                    ),
                  ),
                ),
              );
            }),
            // ─── Özel Renk Çemberi Butonu ───
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: IconButton(
                onPressed: () => _showColorPicker(),
                icon: Icon(
                  Icons.palette_outlined,
                  color: theme.colorScheme.primary,
                  size: 26,
                ),
                tooltip: 'Özel Renk Seç (Renk Çemberi)',
              ),
            ),
            const Divider(height: 16),
            const Text('Kalınlık', style: TextStyle(fontSize: 9)),
            RotatedBox(
              quarterTurns: -1,
              child: SizedBox(
                width: 100,
                child: Slider(
                  value: ref.watch(penSizeProvider),
                  min: 1, max: 20,
                  onChanged: (v) => ref.read(penSizeProvider.notifier).state = v,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _shapeIcon(ShapeType s) {
    switch (s) {
      case ShapeType.line: return Icons.horizontal_rule;
      case ShapeType.rectangle: return Icons.crop_square;
      case ShapeType.circle: return Icons.circle_outlined;
      case ShapeType.triangle: return Icons.change_history;
      case ShapeType.arrow: return Icons.arrow_right_alt;
    }
  }

  void _handleKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent) return;
    final ctrl = HardwareKeyboard.instance.isControlPressed || HardwareKeyboard.instance.isMetaPressed;
    if (ctrl && event.logicalKey == LogicalKeyboardKey.keyZ) {
      HardwareKeyboard.instance.isShiftPressed ? _controller.redo() : _controller.undo();
    } else if (ctrl && event.logicalKey == LogicalKeyboardKey.keyY) {
      _controller.redo();
    } else if (ctrl && event.logicalKey == LogicalKeyboardKey.keyS) {
      _save();
    }
  }

  void _addTextItem() {
    _controller.addTextItem(TextItem(id: _uuid.v4(), pageId: widget.page.id, x: 100, y: 200));
  }

  void _addTodoItem() {
    _controller.addTodo(TodoItem(id: _uuid.v4(), pageId: widget.page.id, x: 80, y: 200 + _controller.state.todoItems.length * 40));
  }

  void _showStickerPicker() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => StickerPicker(
        onStickerSelected: (assetPath, filePath) {
          _controller.addSticker(StickerItem(id: _uuid.v4(), pageId: widget.page.id, x: 150, y: 300, assetPath: assetPath, filePath: filePath));
          Navigator.of(ctx).pop();
        },
      ),
    );
  }

  void _changePaperType(PaperType type) {
    final updated = _controller.state.page.copyWith(paperType: type);
    _controller.addTextItem(TextItem(id: '', pageId: widget.page.id, x: -1, y: -1));
    _controller.undo();
    setState(() {});
    // Sayfanın paperType'ını güncelle
    ref.read(allPagesProvider.notifier).updatePage(updated);
  }

  void _export(String format) {
    ExportHelper.export(
      context: context, page: widget.page,
      strokes: _controller.state.strokes,
      textItems: _controller.state.textItems,
      stickers: _controller.state.stickers,
      format: format,
    );
  }

  void _showColorPicker() {
    final currentColor = Color(ref.read(selectedColorProvider));
    Color pickerColor = currentColor;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Renk Seçici', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: HueRingPicker(
            pickerColor: pickerColor,
            onColorChanged: (color) {
              pickerColor = color;
            },
            enableAlpha: false,
            displayThumbColor: true,
          ),
        ),
        actions: [
          TextButton(
            child: const Text('İptal'),
            onPressed: () => Navigator.of(ctx).pop(),
          ),
          FilledButton(
            child: const Text('Seç'),
            onPressed: () {
              ref.read(selectedColorProvider.notifier).state = pickerColor.toARGB32();
              Navigator.of(ctx).pop();
            },
          ),
        ],
      ),
    );
  }
}

/// Gelişmiş kağıt arka planları
class _TemplateBackground extends StatelessWidget {
  final PaperType paperType;
  const _TemplateBackground({required this.paperType});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return CustomPaint(
      size: const Size(EditorConstants.pageWidth, EditorConstants.pageHeight),
      painter: _TemplatePainter(isDark: isDark, paperType: paperType),
    );
  }
}

class _TemplatePainter extends CustomPainter {
  final bool isDark;
  final PaperType paperType;
  _TemplatePainter({required this.isDark, required this.paperType});

  @override
  void paint(Canvas canvas, Size size) {
    // Arka plan
    final bg = isDark ? const Color(0xFF252640) : AppColors.paperWhite;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), Paint()..color = bg);

    final lineColor = isDark ? Colors.white.withValues(alpha: 0.06) : AppColors.paperGrid.withValues(alpha: 0.5);
    final accentColor = isDark ? const Color(0x30FF6B8A) : const Color(0x30E74C3C);
    final headerColor = isDark ? Colors.white.withValues(alpha: 0.1) : AppColors.accentPrimary.withValues(alpha: 0.3);

    switch (paperType) {
      case PaperType.blank:
        break; // Sadece arka plan

      case PaperType.lined:
        _drawLined(canvas, size, lineColor, accentColor, headerColor);

      case PaperType.dotGrid:
        _drawDotGrid(canvas, size, lineColor);

      case PaperType.squareGrid:
        _drawSquareGrid(canvas, size, lineColor);

      case PaperType.cornell:
        _drawCornell(canvas, size, lineColor, accentColor, headerColor);

      case PaperType.todoList:
        _drawTodoTemplate(canvas, size, lineColor, headerColor);

      case PaperType.meetingNotes:
        _drawMeetingNotes(canvas, size, lineColor, headerColor);

      case PaperType.weeklyPlan:
        _drawLined(canvas, size, lineColor, accentColor, headerColor);

      case PaperType.dailyPlan:
        _drawLined(canvas, size, lineColor, accentColor, headerColor);
    }
  }

  void _drawLined(Canvas canvas, Size size, Color lineColor, Color accentColor, Color headerColor) {
    final linePaint = Paint()..color = lineColor..strokeWidth = 1;
    const spacing = 30.0;
    const headerH = 80.0;

    for (double y = headerH; y < size.height; y += spacing) {
      canvas.drawLine(Offset(40, y), Offset(size.width - 40, y), linePaint);
    }
    canvas.drawLine(const Offset(70, 0), Offset(70, size.height), Paint()..color = accentColor..strokeWidth = 1.5);
    canvas.drawLine(Offset(40, headerH), Offset(size.width - 40, headerH), Paint()..color = headerColor..strokeWidth = 2);
  }

  void _drawDotGrid(Canvas canvas, Size size, Color dotColor) {
    final dotPaint = Paint()..color = dotColor;
    const spacing = 25.0;
    for (double x = 30; x < size.width - 20; x += spacing) {
      for (double y = 30; y < size.height - 20; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1.5, dotPaint);
      }
    }
  }

  void _drawSquareGrid(Canvas canvas, Size size, Color gridColor) {
    final gridPaint = Paint()..color = gridColor..strokeWidth = 0.5;
    const spacing = 25.0;
    for (double x = 30; x < size.width - 20; x += spacing) {
      canvas.drawLine(Offset(x, 30), Offset(x, size.height - 20), gridPaint);
    }
    for (double y = 30; y < size.height - 20; y += spacing) {
      canvas.drawLine(Offset(30, y), Offset(size.width - 20, y), gridPaint);
    }
  }

  void _drawCornell(Canvas canvas, Size size, Color lineColor, Color accentColor, Color headerColor) {
    final paint = Paint()..color = lineColor..strokeWidth = 1;
    final accentPaint = Paint()..color = accentColor..strokeWidth = 2;
    final headerPaint = Paint()..color = headerColor..strokeWidth = 2;

    const headerH = 80.0;
    const cueWidth = 180.0;
    const summaryH = 150.0;

    // Başlık çizgisi
    canvas.drawLine(Offset(40, headerH), Offset(size.width - 40, headerH), headerPaint);
    // Cue sütun çizgisi
    canvas.drawLine(Offset(cueWidth, headerH), Offset(cueWidth, size.height - summaryH), accentPaint);
    // Özet çizgisi
    canvas.drawLine(Offset(40, size.height - summaryH), Offset(size.width - 40, size.height - summaryH), accentPaint);

    // Not satırları (sağ alan)
    const spacing = 28.0;
    for (double y = headerH + spacing; y < size.height - summaryH; y += spacing) {
      canvas.drawLine(Offset(cueWidth + 10, y), Offset(size.width - 40, y), paint);
    }
    // Cue satırları (sol alan)
    for (double y = headerH + spacing * 2; y < size.height - summaryH; y += spacing * 2) {
      canvas.drawLine(Offset(50, y), Offset(cueWidth - 10, y), paint);
    }
  }

  void _drawTodoTemplate(Canvas canvas, Size size, Color lineColor, Color headerColor) {
    final paint = Paint()..color = lineColor..strokeWidth = 1;
    final headerPaint = Paint()..color = headerColor..strokeWidth = 2;

    const headerH = 80.0;
    canvas.drawLine(Offset(40, headerH), Offset(size.width - 40, headerH), headerPaint);

    const spacing = 40.0;
    final checkPaint = Paint()..color = lineColor..strokeWidth = 1.5..style = PaintingStyle.stroke;
    for (double y = headerH + spacing; y < size.height - 40; y += spacing) {
      canvas.drawRect(Rect.fromLTWH(55, y - 8, 16, 16), checkPaint);
      canvas.drawLine(Offset(85, y + 4), Offset(size.width - 40, y + 4), paint);
    }
  }

  void _drawMeetingNotes(Canvas canvas, Size size, Color lineColor, Color headerColor) {
    final paint = Paint()..color = lineColor..strokeWidth = 1;
    final headerPaint = Paint()..color = headerColor..strokeWidth = 2;

    const headerH = 100.0;
    canvas.drawLine(Offset(40, headerH), Offset(size.width - 40, headerH), headerPaint);

    const sections = ['KATILIMCILAR', 'GÜNDEM', 'NOTLAR', 'AKSİYONLAR'];
    const sectionH = 250.0;

    for (int i = 0; i < sections.length; i++) {
      final y = headerH + i * sectionH;
      if (y > size.height - 40) break;
      canvas.drawLine(Offset(40, y), Offset(size.width - 40, y), headerPaint);

      // Satırlar
      for (double ly = y + 30; ly < y + sectionH && ly < size.height - 40; ly += 28) {
        canvas.drawLine(Offset(50, ly), Offset(size.width - 40, ly), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TemplatePainter old) =>
      old.isDark != isDark || old.paperType != paperType;
}

/// To-Do widget — canvas üzerinde checkbox
class _TodoWidget extends StatefulWidget {
  final TodoItem item;
  final VoidCallback onToggle;
  final ValueChanged<TodoItem> onUpdate;
  final VoidCallback onDelete;

  const _TodoWidget({super.key, required this.item, required this.onToggle, required this.onUpdate, required this.onDelete});

  @override
  State<_TodoWidget> createState() => _TodoWidgetState();
}

class _TodoWidgetState extends State<_TodoWidget> {
  late double _x, _y;
  late TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _x = widget.item.x;
    _y = widget.item.y;
    _textController = TextEditingController(text: widget.item.text);
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: _x,
      top: _y,
      child: GestureDetector(
        onPanUpdate: (d) => setState(() { _x += d.delta.dx; _y += d.delta.dy; }),
        onPanEnd: (_) => widget.onUpdate(widget.item.copyWith(x: _x, y: _y)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              onTap: widget.onToggle,
              child: Container(
                width: 24, height: 24,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: widget.item.isCompleted ? Colors.green : Colors.grey, width: 2),
                  color: widget.item.isCompleted ? Colors.green.withValues(alpha: 0.1) : null,
                ),
                child: widget.item.isCompleted ? const Icon(Icons.check, size: 16, color: Colors.green) : null,
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 250,
              child: TextField(
                controller: _textController,
                style: TextStyle(
                  fontSize: 14,
                  decoration: widget.item.isCompleted ? TextDecoration.lineThrough : null,
                  color: widget.item.isCompleted ? Colors.grey : null,
                ),
                decoration: const InputDecoration(border: InputBorder.none, isDense: true, hintText: 'Görev yazın...'),
                onChanged: (t) => widget.onUpdate(widget.item.copyWith(text: t)),
              ),
            ),
            InkWell(
              onTap: widget.onDelete,
              child: const Icon(Icons.close, size: 16, color: Colors.red),
            ),
          ],
        ),
      ),
    );
  }
}

/// Sticker widget
class _StickerWidget extends StatefulWidget {
  final StickerItem sticker;
  final ValueChanged<StickerItem> onUpdate;
  final VoidCallback onDelete;
  const _StickerWidget({super.key, required this.sticker, required this.onUpdate, required this.onDelete});

  @override
  State<_StickerWidget> createState() => _StickerWidgetState();
}

class _StickerWidgetState extends State<_StickerWidget> {
  late double _x, _y, _w, _h;
  bool _selected = false;

  @override
  void initState() {
    super.initState();
    _x = widget.sticker.x; _y = widget.sticker.y;
    _w = widget.sticker.width; _h = widget.sticker.height;
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: _x, top: _y,
      child: GestureDetector(
        onTap: () => setState(() => _selected = !_selected),
        onPanUpdate: (d) => setState(() { _x += d.delta.dx; _y += d.delta.dy; }),
        onPanEnd: (_) => widget.onUpdate(widget.sticker.copyWith(x: _x, y: _y)),
        child: Container(
          width: _w, height: _h,
          decoration: _selected ? BoxDecoration(border: Border.all(color: Colors.blue, width: 1.5), borderRadius: BorderRadius.circular(4)) : null,
          child: Stack(
            children: [
              Center(child: _buildIcon(widget.sticker.assetPath ?? '')),
              if (_selected) Positioned(right: 0, top: 0, child: InkWell(
                onTap: widget.onDelete,
                child: Container(padding: const EdgeInsets.all(2), decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle), child: const Icon(Icons.close, size: 14, color: Colors.white)),
              )),
              if (_selected) Positioned(right: 0, bottom: 0, child: GestureDetector(
                onPanUpdate: (d) => setState(() { _w = (_w + d.delta.dx).clamp(30.0, 500.0); _h = (_h + d.delta.dy).clamp(30.0, 500.0); }),
                onPanEnd: (_) => widget.onUpdate(widget.sticker.copyWith(width: _w, height: _h)),
                child: Container(width: 16, height: 16, decoration: BoxDecoration(color: Colors.blue, borderRadius: BorderRadius.circular(2)), child: const Icon(Icons.open_in_full, size: 10, color: Colors.white)),
              )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIcon(String path) {
    final name = path.split('/').last.replaceAll('.svg', '');
    switch (name) {
      case 'star': return Icon(Icons.star, size: _w * 0.6, color: const Color(0xFFFFD700));
      case 'heart': return Icon(Icons.favorite, size: _w * 0.6, color: const Color(0xFFFF6B8A));
      case 'checkbox': return Icon(Icons.check_box, size: _w * 0.6, color: const Color(0xFF4CAF50));
      case 'arrow': return Icon(Icons.arrow_forward, size: _w * 0.6, color: const Color(0xFF333333));
      case 'tape': return Icon(Icons.bookmark, size: _w * 0.6, color: const Color(0xFFFFEB3B));
      default: return Icon(Icons.image, size: _w * 0.6, color: Colors.grey);
    }
  }
}
