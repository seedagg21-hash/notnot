/// Repository implementasyonu — web uyumlu.
library;

import 'package:planner_app/features/planner/data/datasources/local_datasource.dart';
import 'package:planner_app/features/planner/domain/entities/planner_entities.dart';
import 'package:planner_app/features/planner/domain/repositories/page_repository.dart';

class PageRepositoryImpl implements PageRepository {
  final LocalDataSource _dataSource;
  final Map<String, PlannerPage> _cache = {};
  bool _cacheLoaded = false;

  PageRepositoryImpl(this._dataSource);

  Future<void> _ensureCache() async {
    if (_cacheLoaded) return;
    final pages = await _dataSource.loadAllPages();
    for (final page in pages) {
      _cache[page.id] = page;
    }
    _cacheLoaded = true;
  }

  @override
  Future<List<PlannerPage>> getAllPages() async {
    await _ensureCache();
    return _cache.values.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  @override
  Future<PlannerPage?> getPageByDate(String dateKey, ViewType viewType) async {
    await _ensureCache();
    try {
      return _cache.values.firstWhere(
        (p) => p.dateKey == dateKey && p.viewType == viewType,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> savePage(PlannerPage page) async {
    _cache[page.id] = page;
    await _dataSource.savePage(page);
  }

  @override
  Future<void> deletePage(String pageId) async {
    _cache.remove(pageId);
    await _dataSource.deletePage(pageId);
  }

  @override
  Future<List<PlannerPage>> getPagesByDateRange(String startDate, String endDate) async {
    await _ensureCache();
    return _cache.values
        .where((p) => p.dateKey.compareTo(startDate) >= 0 && p.dateKey.compareTo(endDate) <= 0)
        .toList()..sort((a, b) => a.dateKey.compareTo(b.dateKey));
  }

  @override
  Future<String> exportAllAsJson() async => _dataSource.exportAll();

  @override
  Future<void> importFromJson(String jsonData) async {
    await _dataSource.importAll(jsonData);
    _cacheLoaded = false;
    _cache.clear();
  }

  // ─── To-Do ───

  @override
  Future<List<TodoItem>> getAllTodos() => _dataSource.loadTodos();

  @override
  Future<void> saveTodos(List<TodoItem> todos) => _dataSource.saveTodos(todos);

  // ─── Notes ───

  @override
  Future<List<NoteItem>> getAllNotes() => _dataSource.loadNotes();

  @override
  Future<void> saveNotes(List<NoteItem> notes) => _dataSource.saveNotes(notes);
}
