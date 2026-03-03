/// Çizim Canvas — gelişmiş ink motoru.
/// Kalem türlerine göre farklı çizim efektleri.
/// Şekil ve cetvel aracı desteği.
library;

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:planner_app/features/editor/presentation/controllers/editor_controller.dart';
import 'package:planner_app/features/planner/domain/entities/planner_entities.dart';
import 'package:planner_app/core/constants/app_constants.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// Çizim canvas'ı
class DrawingCanvas extends StatefulWidget {
  final EditorController controller;
  final ToolType currentTool;
  final int currentColor;
  final double penSize;
  final double highlighterSize;
  final ShapeType? currentShape;

  const DrawingCanvas({
    super.key,
    required this.controller,
    required this.currentTool,
    required this.currentColor,
    required this.penSize,
    required this.highlighterSize,
    this.currentShape,
  });

  @override
  State<DrawingCanvas> createState() => _DrawingCanvasState();
}

class _DrawingCanvasState extends State<DrawingCanvas> {
  bool get _isDrawingTool =>
      widget.currentTool == ToolType.pen ||
      widget.currentTool == ToolType.pencil ||
      widget.currentTool == ToolType.marker ||
      widget.currentTool == ToolType.fountainPen ||
      widget.currentTool == ToolType.highlighter ||
      widget.currentTool == ToolType.eraser ||
      widget.currentTool == ToolType.shape ||
      widget.currentTool == ToolType.ruler;

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: _isDrawingTool ? _onPointerDown : null,
      onPointerMove: _isDrawingTool ? _onPointerMove : null,
      onPointerUp: _isDrawingTool ? _onPointerUp : null,
      child: RepaintBoundary(
        child: ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) {
            return CustomPaint(
              size: const Size(EditorConstants.pageWidth, EditorConstants.pageHeight),
              painter: _StrokePainter(
                strokes: widget.controller.state.strokes,
                activeStroke: widget.controller.state.activeStroke,
              ),
              child: const SizedBox.expand(),
            );
          },
        ),
      ),
    );
  }

  void _onPointerDown(PointerDownEvent event) {
    if (widget.currentTool == ToolType.eraser) {
      widget.controller.eraseAt(event.localPosition.dx, event.localPosition.dy, EditorConstants.defaultEraserSize);
      return;
    }

    final isHighlighter = widget.currentTool == ToolType.highlighter;
    final isMarker = widget.currentTool == ToolType.marker;
    final isPencil = widget.currentTool == ToolType.pencil;

    double size = widget.penSize;
    double opacity = 1.0;
    int color = widget.currentColor;

    if (isHighlighter) {
      size = widget.highlighterSize;
      opacity = 0.35;
      color = (widget.currentColor & 0x00FFFFFF) | 0x60000000;
    } else if (isMarker) {
      size = widget.penSize * 3;
      opacity = 0.7;
    } else if (isPencil) {
      size = widget.penSize * 0.6;
      opacity = 0.6;
      // Kurşun kalem gri tonunda
      color = (widget.currentColor & 0x00FFFFFF) | 0x99000000;
    } else if (widget.currentTool == ToolType.fountainPen) {
      size = widget.penSize * 1.5; // Daha kalın, basınca çok duyarlı
    }

    final stroke = Stroke(
      id: _uuid.v4(),
      pageId: widget.controller.state.page.id,
      toolType: widget.currentTool,
      color: color, size: size, opacity: opacity,
      points: [DrawPoint(
        x: event.localPosition.dx, y: event.localPosition.dy,
        pressure: event.pressure > 0 ? event.pressure : 1.0,
        timestamp: DateTime.now().millisecondsSinceEpoch,
      )],
      shapeType: widget.currentTool == ToolType.shape ? widget.currentShape : null,
    );
    widget.controller.startStroke(stroke);
  }

  void _onPointerMove(PointerMoveEvent event) {
    if (widget.currentTool == ToolType.eraser) {
      widget.controller.eraseAt(event.localPosition.dx, event.localPosition.dy, EditorConstants.defaultEraserSize);
      return;
    }
    widget.controller.addPoint(DrawPoint(
      x: event.localPosition.dx, y: event.localPosition.dy,
      pressure: event.pressure > 0 ? event.pressure : 1.0,
      timestamp: DateTime.now().millisecondsSinceEpoch,
    ));
  }

  void _onPointerUp(PointerUpEvent event) {
    if (widget.currentTool == ToolType.eraser) return;
    widget.controller.endStroke();
  }
}

/// Gelişmiş stroke çizici
class _StrokePainter extends CustomPainter {
  final List<Stroke> strokes;
  final Stroke? activeStroke;
  _StrokePainter({required this.strokes, this.activeStroke});

  @override
  void paint(Canvas canvas, Size size) {
    for (final stroke in strokes) {
      _drawStroke(canvas, stroke);
    }
    if (activeStroke != null) {
      _drawStroke(canvas, activeStroke!);
    }
  }

  void _drawStroke(Canvas canvas, Stroke stroke) {
    if (stroke.points.isEmpty) return;

    // Şekil aracı — ilk ve son noktadan şekil çiz
    if (stroke.toolType == ToolType.shape && stroke.shapeType != null && stroke.points.length >= 2) {
      _drawShape(canvas, stroke);
      return;
    }

    // Cetvel — düz çizgi
    if (stroke.toolType == ToolType.ruler && stroke.points.length >= 2) {
      final paint = Paint()
        ..color = Color(stroke.color).withValues(alpha: stroke.opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke.size
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        Offset(stroke.points.first.x, stroke.points.first.y),
        Offset(stroke.points.last.x, stroke.points.last.y),
        paint,
      );
      return;
    }

    if (stroke.points.length < 2) return;

    final paint = Paint()
      ..color = Color(stroke.color).withValues(alpha: stroke.opacity)
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    if (stroke.toolType == ToolType.highlighter || stroke.toolType == ToolType.marker) {
      paint.blendMode = BlendMode.multiply;
    }

    // Basınca duyarlı çizim
    final points = stroke.points;
    for (int i = 0; i < points.length - 1; i++) {
      final p1 = points[i];
      final p2 = points[i + 1];

      double pressureFactor = (p1.pressure + p2.pressure) / 2;

      // Dolma kalem: basınç etkisi daha güçlü
      if (stroke.toolType == ToolType.fountainPen) {
        pressureFactor = pressureFactor * pressureFactor; // Kuadratik basınç
      }

      paint.strokeWidth = stroke.size * pressureFactor;
      canvas.drawLine(Offset(p1.x, p1.y), Offset(p2.x, p2.y), paint);
    }
  }

  /// Şekil çizici
  void _drawShape(Canvas canvas, Stroke stroke) {
    final paint = Paint()
      ..color = Color(stroke.color).withValues(alpha: stroke.opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke.size
      ..strokeCap = StrokeCap.round;

    final first = stroke.points.first;
    final last = stroke.points.last;
    final rect = Rect.fromPoints(Offset(first.x, first.y), Offset(last.x, last.y));

    switch (stroke.shapeType!) {
      case ShapeType.rectangle:
        canvas.drawRect(rect, paint);
      case ShapeType.circle:
        canvas.drawOval(rect, paint);
      case ShapeType.line:
        canvas.drawLine(Offset(first.x, first.y), Offset(last.x, last.y), paint);
      case ShapeType.triangle:
        final path = Path()
          ..moveTo(rect.center.dx, rect.top)
          ..lineTo(rect.left, rect.bottom)
          ..lineTo(rect.right, rect.bottom)
          ..close();
        canvas.drawPath(path, paint);
      case ShapeType.arrow:
        canvas.drawLine(Offset(first.x, first.y), Offset(last.x, last.y), paint);
        // Ok ucu
        final angle = math.atan2(last.y - first.y, last.x - first.x);
        const arrowLen = 15.0;
        canvas.drawLine(
          Offset(last.x, last.y),
          Offset(last.x - arrowLen * math.cos(angle - 0.4), last.y - arrowLen * math.sin(angle - 0.4)),
          paint,
        );
        canvas.drawLine(
          Offset(last.x, last.y),
          Offset(last.x - arrowLen * math.cos(angle + 0.4), last.y - arrowLen * math.sin(angle + 0.4)),
          paint,
        );
    }
  }

  @override
  bool shouldRepaint(covariant _StrokePainter old) {
    if (activeStroke != null) return true;
    return old.strokes.length != strokes.length;
  }
}
