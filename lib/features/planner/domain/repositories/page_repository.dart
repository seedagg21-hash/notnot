/// Sayfa deposu arayüzü (Repository Interface).
library;

import '../entities/planner_entities.dart';

abstract class PageRepository {
  Future<List<PlannerPage>> getAllPages();
  Future<PlannerPage?> getPageByDate(String dateKey, ViewType viewType);
  Future<void> savePage(PlannerPage page);
  Future<void> deletePage(String pageId);
  Future<List<PlannerPage>> getPagesByDateRange(String startDate, String endDate);
  Future<String> exportAllAsJson();
  Future<void> importFromJson(String jsonData);

  // ─── To-Do ───
  Future<List<TodoItem>> getAllTodos();
  Future<void> saveTodos(List<TodoItem> todos);

  // ─── Notes ───
  Future<List<NoteItem>> getAllNotes();
  Future<void> saveNotes(List<NoteItem> notes);
}
