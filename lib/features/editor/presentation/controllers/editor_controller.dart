/// Editör Controller — ChangeNotifier tabanlı, TodoItem desteği eklendi.
library;

import 'package:flutter/foundation.dart';
import 'package:planner_app/features/planner/domain/entities/planner_entities.dart';
import 'package:planner_app/core/constants/app_constants.dart';

/// Editör state
class EditorState {
  final PlannerPage page;
  final List<Stroke> strokes;
  final List<TextItem> textItems;
  final List<StickerItem> stickers;
  final List<TodoItem> todoItems;
  final Stroke? activeStroke;
  final bool isDirty;

  const EditorState({
    required this.page,
    this.strokes = const [],
    this.textItems = const [],
    this.stickers = const [],
    this.todoItems = const [],
    this.activeStroke,
    this.isDirty = false,
  });

  EditorState copyWith({
    PlannerPage? page,
    List<Stroke>? strokes,
    List<TextItem>? textItems,
    List<StickerItem>? stickers,
    List<TodoItem>? todoItems,
    Stroke? activeStroke,
    bool? isDirty,
    bool clearActiveStroke = false,
  }) {
    return EditorState(
      page: page ?? this.page,
      strokes: strokes ?? this.strokes,
      textItems: textItems ?? this.textItems,
      stickers: stickers ?? this.stickers,
      todoItems: todoItems ?? this.todoItems,
      activeStroke: clearActiveStroke ? null : (activeStroke ?? this.activeStroke),
      isDirty: isDirty ?? this.isDirty,
    );
  }
}

/// Editör Controller — tam özellikli
class EditorController extends ChangeNotifier {
  EditorState _state;

  EditorController(PlannerPage page)
      : _state = EditorState(
          page: page,
          strokes: List.from(page.strokes),
          textItems: List.from(page.textItems),
          stickers: List.from(page.stickers),
          todoItems: List.from(page.todoItems),
        );

  EditorState get state => _state;

  void _setState(EditorState newState) {
    _state = newState;
    notifyListeners();
  }

  // ─── Undo/Redo ───
  final List<EditorState> _undoStack = [];
  final List<EditorState> _redoStack = [];
  bool get canUndo => _undoStack.isNotEmpty;
  bool get canRedo => _redoStack.isNotEmpty;

  void _saveSnapshot() {
    _undoStack.add(_state);
    _redoStack.clear();
    if (_undoStack.length > EditorConstants.maxUndoSteps) _undoStack.removeAt(0);
  }

  void undo() {
    if (!canUndo) return;
    _redoStack.add(_state);
    _setState(_undoStack.removeLast());
  }

  void redo() {
    if (!canRedo) return;
    _undoStack.add(_state);
    _setState(_redoStack.removeLast());
  }

  // ─── Çizim ───
  void startStroke(Stroke stroke) {
    _setState(_state.copyWith(activeStroke: stroke));
  }

  void addPoint(DrawPoint point) {
    if (_state.activeStroke == null) return;
    final updated = _state.activeStroke!.copyWith(
      points: [..._state.activeStroke!.points, point],
    );
    _setState(_state.copyWith(activeStroke: updated));
  }

  void endStroke() {
    if (_state.activeStroke == null) return;
    if (_state.activeStroke!.points.length < 2) {
      _setState(_state.copyWith(clearActiveStroke: true));
      return;
    }
    _saveSnapshot();
    final smoothed = _smoothStroke(_state.activeStroke!);
    _setState(_state.copyWith(
      strokes: [..._state.strokes, smoothed],
      clearActiveStroke: true,
      isDirty: true,
    ));
  }

  void eraseAt(double x, double y, double radius) {
    final toRemove = <int>[];
    for (int i = 0; i < _state.strokes.length; i++) {
      for (final p in _state.strokes[i].points) {
        final dx = p.x - x;
        final dy = p.y - y;
        if (dx * dx + dy * dy < radius * radius) {
          toRemove.add(i);
          break;
        }
      }
    }
    if (toRemove.isNotEmpty) {
      _saveSnapshot();
      final newStrokes = List<Stroke>.from(_state.strokes);
      for (final i in toRemove.reversed) {
        newStrokes.removeAt(i);
      }
      _setState(_state.copyWith(strokes: newStrokes, isDirty: true));
    }
  }

  // ─── Metin ───
  void addTextItem(TextItem item) {
    _saveSnapshot();
    _setState(_state.copyWith(textItems: [..._state.textItems, item], isDirty: true));
  }

  void updateTextItem(TextItem updated) {
    _saveSnapshot();
    final items = _state.textItems.map((t) => t.id == updated.id ? updated : t).toList();
    _setState(_state.copyWith(textItems: items, isDirty: true));
  }

  void removeTextItem(String id) {
    _saveSnapshot();
    _setState(_state.copyWith(
      textItems: _state.textItems.where((t) => t.id != id).toList(), isDirty: true,
    ));
  }

  // ─── Sticker ───
  void addSticker(StickerItem sticker) {
    _saveSnapshot();
    _setState(_state.copyWith(stickers: [..._state.stickers, sticker], isDirty: true));
  }

  void updateSticker(StickerItem updated) {
    _saveSnapshot();
    final items = _state.stickers.map((s) => s.id == updated.id ? updated : s).toList();
    _setState(_state.copyWith(stickers: items, isDirty: true));
  }

  void removeSticker(String id) {
    _saveSnapshot();
    _setState(_state.copyWith(
      stickers: _state.stickers.where((s) => s.id != id).toList(), isDirty: true,
    ));
  }

  // ─── To-Do ───
  void addTodo(TodoItem item) {
    _saveSnapshot();
    _setState(_state.copyWith(todoItems: [..._state.todoItems, item], isDirty: true));
  }

  void updateTodo(TodoItem updated) {
    _saveSnapshot();
    final items = _state.todoItems.map((t) => t.id == updated.id ? updated : t).toList();
    _setState(_state.copyWith(todoItems: items, isDirty: true));
  }

  void toggleTodo(String id) {
    _saveSnapshot();
    final items = _state.todoItems.map((t) {
      if (t.id == id) return t.copyWith(isCompleted: !t.isCompleted);
      return t;
    }).toList();
    _setState(_state.copyWith(todoItems: items, isDirty: true));
  }

  void removeTodo(String id) {
    _saveSnapshot();
    _setState(_state.copyWith(
      todoItems: _state.todoItems.where((t) => t.id != id).toList(), isDirty: true,
    ));
  }

  // ─── Kaydetme ───
  PlannerPage getUpdatedPage() {
    return _state.page.copyWith(
      strokes: _state.strokes,
      textItems: _state.textItems,
      stickers: _state.stickers,
      todoItems: _state.todoItems,
      updatedAt: DateTime.now(),
    );
  }

  void markClean() => _setState(_state.copyWith(isDirty: false));

  // ─── Smoothing ───
  Stroke _smoothStroke(Stroke stroke) {
    if (stroke.points.length < 3) return stroke;
    final window = EditorConstants.smoothingWindow;
    final smoothed = <DrawPoint>[stroke.points.first];
    final points = stroke.points;
    for (int i = 1; i < points.length - 1; i++) {
      double sumX = 0, sumY = 0, sumP = 0;
      int count = 0;
      for (int j = i - window; j <= i + window; j++) {
        if (j >= 0 && j < points.length) {
          sumX += points[j].x;
          sumY += points[j].y;
          sumP += points[j].pressure;
          count++;
        }
      }
      smoothed.add(DrawPoint(
        x: sumX / count, y: sumY / count,
        pressure: sumP / count, timestamp: points[i].timestamp,
      ));
    }
    smoothed.add(points.last);
    return stroke.copyWith(points: smoothed);
  }
}
