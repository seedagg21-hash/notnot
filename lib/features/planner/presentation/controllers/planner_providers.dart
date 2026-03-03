/// Gelişmiş Riverpod Provider'lar — Todo, Notes ve PageTheme desteği ile.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:planner_app/core/theme/app_theme.dart';
import 'package:planner_app/features/planner/data/datasources/local_datasource.dart';
import 'package:planner_app/features/planner/data/repositories/page_repository_impl.dart';
import 'package:planner_app/features/planner/domain/entities/planner_entities.dart';
import 'package:planner_app/features/planner/domain/repositories/page_repository.dart';
import 'package:planner_app/core/utils/date_utils.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

// ─── Temel Provider'lar ─────────────────────────────────

final localDataSourceProvider = Provider<LocalDataSource>((ref) => LocalDataSource());

final pageRepositoryProvider = Provider<PageRepository>((ref) {
  return PageRepositoryImpl(ref.read(localDataSourceProvider));
});

// ─── Tema Provider ──────────────────────────────────────

final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  return ThemeModeNotifier();
});

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier() : super(ThemeMode.system) { _load(); }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final mode = prefs.getString('themeMode') ?? 'system';
    state = ThemeMode.values.firstWhere((m) => m.name == mode, orElse: () => ThemeMode.system);
  }

  Future<void> setMode(ThemeMode mode) async {
    state = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('themeMode', mode.name);
  }
}

// ─── Sayfa Arkaplan Teması Provider ─────────────────────

final pageThemeProvider = StateNotifierProvider<PageThemeNotifier, PageTheme>((ref) {
  return PageThemeNotifier();
});

class PageThemeNotifier extends StateNotifier<PageTheme> {
  PageThemeNotifier() : super(PageTheme.kremKagit) { _load(); }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString('pageTheme') ?? PageTheme.kremKagit.name;
    state = PageTheme.values.firstWhere(
      (t) => t.name == name,
      orElse: () => PageTheme.kremKagit,
    );
  }

  Future<void> setTheme(PageTheme theme) async {
    state = theme;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('pageTheme', theme.name);
  }
}

// ─── Navigasyon ─────────────────────────────────────────

final selectedTabProvider = StateProvider<int>((ref) => 0);

// ─── Ajanda ─────────────────────────────────────────────

final selectedDateProvider = StateProvider<DateTime>((ref) => DateUtils2.today());
final plannerViewTypeProvider = StateProvider<ViewType>((ref) => ViewType.daily);

// ─── Kağıt tipi seçimi ─────────────────────────────────
final selectedPaperTypeProvider = StateProvider<PaperType>((ref) => PaperType.lined);

// ─── Sayfa Controller ───────────────────────────────────

final allPagesProvider = StateNotifierProvider<AllPagesNotifier, AsyncValue<List<PlannerPage>>>((ref) {
  return AllPagesNotifier(ref.read(pageRepositoryProvider));
});

class AllPagesNotifier extends StateNotifier<AsyncValue<List<PlannerPage>>> {
  final PageRepository _repo;

  AllPagesNotifier(this._repo) : super(const AsyncValue.loading()) { loadAll(); }

  Future<void> loadAll() async {
    try {
      final pages = await _repo.getAllPages();
      state = AsyncValue.data(pages);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<PlannerPage> getOrCreatePage(String dateKey, ViewType viewType, {PaperType paperType = PaperType.lined}) async {
    final existing = await _repo.getPageByDate(dateKey, viewType);
    if (existing != null) return existing;

    final now = DateTime.now();
    final page = PlannerPage(
      id: _uuid.v4(),
      dateKey: dateKey,
      viewType: viewType,
      paperType: paperType,
      createdAt: now,
      updatedAt: now,
    );
    await _repo.savePage(page);
    await loadAll();
    return page;
  }

  Future<void> updatePage(PlannerPage page) async {
    final updated = page.copyWith(updatedAt: DateTime.now());
    await _repo.savePage(updated);
    await loadAll();
  }

  Future<void> removePage(String pageId) async {
    await _repo.deletePage(pageId);
    await loadAll();
  }
}

// ─── Editor State ───────────────────────────────────────

final selectedToolProvider = StateProvider<ToolType>((ref) => ToolType.pen);
final selectedColorProvider = StateProvider<int>((ref) => 0xFF7C3AED); // Antigravity mor varsayılan
final penSizeProvider = StateProvider<double>((ref) => 3.0);
final highlighterSizeProvider = StateProvider<double>((ref) => 20.0);
final smoothingLevelProvider = StateProvider<int>((ref) => 3);
final selectedShapeProvider = StateProvider<ShapeType>((ref) => ShapeType.line);

// ─── Favoriler ──────────────────────────────────────────

final favoritesProvider = StateNotifierProvider<FavoritesNotifier, Set<String>>((ref) {
  return FavoritesNotifier(ref.read(localDataSourceProvider));
});

class FavoritesNotifier extends StateNotifier<Set<String>> {
  final LocalDataSource _ds;
  FavoritesNotifier(this._ds) : super({}) { _load(); }

  Future<void> _load() async {
    state = await _ds.loadFavorites();
  }

  Future<void> toggle(String pageId) async {
    await _ds.toggleFavorite(pageId);
    await _load();
  }

  bool isFavorite(String pageId) => state.contains(pageId);
}

// ─── Bağımsız To-Do List ────────────────────────────────

final globalTodoListProvider = StateNotifierProvider<GlobalTodoNotifier, AsyncValue<List<TodoItem>>>((ref) {
  return GlobalTodoNotifier(ref.read(pageRepositoryProvider));
});

final todoFilterProvider = StateProvider<String>((ref) => 'Genel'); // '' = tümü
final todoCategoryFilterProvider = StateProvider<String>((ref) => ''); // '' = tümü

class GlobalTodoNotifier extends StateNotifier<AsyncValue<List<TodoItem>>> {
  final PageRepository _repo;

  GlobalTodoNotifier(this._repo) : super(const AsyncValue.loading()) { loadAll(); }

  Future<void> loadAll() async {
    try {
      final todos = await _repo.getAllTodos();
      state = AsyncValue.data(todos);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addTodo(TodoItem item) async {
    final current = state.valueOrNull ?? [];
    final updated = [...current, item];
    await _repo.saveTodos(updated);
    state = AsyncValue.data(updated);
  }

  Future<void> updateTodo(TodoItem item) async {
    final current = state.valueOrNull ?? [];
    final updated = current.map((t) => t.id == item.id ? item : t).toList();
    await _repo.saveTodos(updated);
    state = AsyncValue.data(updated);
  }

  Future<void> deleteTodo(String id) async {
    final current = state.valueOrNull ?? [];
    final updated = current.where((t) => t.id != id).toList();
    await _repo.saveTodos(updated);
    state = AsyncValue.data(updated);
  }

  Future<void> toggleComplete(String id) async {
    final current = state.valueOrNull ?? [];
    final updated = current.map((t) {
      if (t.id == id) return t.copyWith(isCompleted: !t.isCompleted);
      return t;
    }).toList();
    await _repo.saveTodos(updated);
    state = AsyncValue.data(updated);
  }
}

// ─── Bağımsız Notes ─────────────────────────────────────

final allNotesProvider = StateNotifierProvider<AllNotesNotifier, AsyncValue<List<NoteItem>>>((ref) {
  return AllNotesNotifier(ref.read(pageRepositoryProvider));
});

final noteSearchProvider = StateProvider<String>((ref) => '');
final noteCategoryFilterProvider = StateProvider<String>((ref) => '');

class AllNotesNotifier extends StateNotifier<AsyncValue<List<NoteItem>>> {
  final PageRepository _repo;

  AllNotesNotifier(this._repo) : super(const AsyncValue.loading()) { loadAll(); }

  Future<void> loadAll() async {
    try {
      final notes = await _repo.getAllNotes();
      // Son güncelleme tarihe göre sırala
      notes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      state = AsyncValue.data(notes);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addNote(NoteItem note) async {
    final current = state.valueOrNull ?? [];
    final updated = [note, ...current];
    await _repo.saveNotes(updated);
    state = AsyncValue.data(updated);
  }

  Future<void> updateNote(NoteItem note) async {
    final current = state.valueOrNull ?? [];
    final updated = current.map((n) => n.id == note.id ? note : n).toList();
    updated.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    await _repo.saveNotes(updated);
    state = AsyncValue.data(updated);
  }

  Future<void> deleteNote(String id) async {
    final current = state.valueOrNull ?? [];
    final updated = current.where((n) => n.id != id).toList();
    await _repo.saveNotes(updated);
    state = AsyncValue.data(updated);
  }
}

// ─── Ayarlar ────────────────────────────────────────────

final defaultTemplateProvider = StateNotifierProvider<DefaultTemplateNotifier, ViewType>((ref) {
  return DefaultTemplateNotifier();
});

class DefaultTemplateNotifier extends StateNotifier<ViewType> {
  DefaultTemplateNotifier() : super(ViewType.daily) { _load(); }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final type = prefs.getString('defaultTemplate') ?? 'daily';
    state = ViewType.values.firstWhere((v) => v.name == type, orElse: () => ViewType.daily);
  }

  Future<void> setTemplate(ViewType type) async {
    state = type;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('defaultTemplate', type.name);
  }
}

final defaultPaperProvider = StateNotifierProvider<DefaultPaperNotifier, PaperType>((ref) {
  return DefaultPaperNotifier();
});

class DefaultPaperNotifier extends StateNotifier<PaperType> {
  DefaultPaperNotifier() : super(PaperType.lined) { _load(); }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final type = prefs.getString('defaultPaper') ?? 'lined';
    state = PaperType.values.firstWhere((p) => p.name == type, orElse: () => PaperType.lined);
  }

  Future<void> setPaper(PaperType type) async {
    state = type;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('defaultPaper', type.name);
  }
}
