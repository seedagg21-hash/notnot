/// Web + Native uyumlu veri kaynağı.
/// Web'de: shared_preferences (localStorage) kullanır.
/// Native'de: JSON dosya sistemi kullanır.
library;

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:planner_app/core/error/error_handler.dart';
import 'package:planner_app/features/planner/domain/entities/planner_entities.dart';

/// Platform bağımsız veri kaynağı
class LocalDataSource {
  static const String _storageKey   = 'planner_pages_data';
  static const String _foldersKey   = 'planner_folders_data';
  static const String _favoritesKey = 'planner_favorites';
  static const String _todosKey     = 'planner_todos_standalone';
  static const String _notesKey     = 'planner_notes_standalone';

  // ─── Sayfalar ───

  Future<List<PlannerPage>> loadAllPages() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = prefs.getString(_storageKey);
      if (data == null || data.isEmpty) return [];
      final list = jsonDecode(data) as List;
      return list
          .map((item) => PlannerPage.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      AppLogger.error('Sayfalar yüklenemedi', e);
      return [];
    }
  }

  Future<PlannerPage?> loadPage(String pageId) async {
    final pages = await loadAllPages();
    try {
      return pages.firstWhere((p) => p.id == pageId);
    } catch (_) {
      return null;
    }
  }

  Future<void> savePage(PlannerPage page) async {
    try {
      final pages = await loadAllPages();
      final index = pages.indexWhere((p) => p.id == page.id);
      if (index >= 0) {
        pages[index] = page;
      } else {
        pages.add(page);
      }
      await _saveAllPages(pages);
    } catch (e) {
      AppLogger.error('Sayfa kaydedilemedi: ${page.id}', e);
      rethrow;
    }
  }

  Future<void> deletePage(String pageId) async {
    try {
      final pages = await loadAllPages();
      pages.removeWhere((p) => p.id == pageId);
      await _saveAllPages(pages);
    } catch (e) {
      AppLogger.error('Sayfa silinemedi: $pageId', e);
    }
  }

  Future<void> _saveAllPages(List<PlannerPage> pages) async {
    final prefs = await SharedPreferences.getInstance();
    final json = jsonEncode(pages.map((p) => p.toJson()).toList());
    await prefs.setString(_storageKey, json);
  }

  Future<String> exportAll() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_storageKey) ?? '[]';
  }

  Future<void> importAll(String jsonData) async {
    try {
      final list = jsonDecode(jsonData) as List;
      for (final item in list) {
        PlannerPage.fromJson(item as Map<String, dynamic>);
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, jsonData);
    } catch (e) {
      AppLogger.error('Veri import hatası', e);
      rethrow;
    }
  }

  // ─── Favoriler ───

  Future<Set<String>> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_favoritesKey) ?? [];
    return list.toSet();
  }

  Future<void> toggleFavorite(String pageId) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_favoritesKey) ?? [];
    final set = list.toSet();
    if (set.contains(pageId)) {
      set.remove(pageId);
    } else {
      set.add(pageId);
    }
    await prefs.setStringList(_favoritesKey, set.toList());
  }

  // ─── Klasörler ───

  Future<List<Map<String, dynamic>>> loadFolders() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_foldersKey);
    if (data == null) return [];
    return (jsonDecode(data) as List).cast<Map<String, dynamic>>();
  }

  Future<void> saveFolders(List<Map<String, dynamic>> folders) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_foldersKey, jsonEncode(folders));
  }

  // ─── Bağımsız To-Do's ───

  Future<List<TodoItem>> loadTodos() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = prefs.getString(_todosKey);
      if (data == null || data.isEmpty) return [];
      final list = jsonDecode(data) as List;
      return list
          .map((item) => TodoItem.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      AppLogger.error('To-dolar yuklenemedi', e);
      return [];
    }
  }

  Future<void> saveTodos(List<TodoItem> todos) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final json = jsonEncode(todos.map((t) => t.toJson()).toList());
      await prefs.setString(_todosKey, json);
    } catch (e) {
      AppLogger.error('To-dolar kaydedilemedi', e);
      rethrow;
    }
  }

  // ─── Bağımsız Notlar ───

  Future<List<NoteItem>> loadNotes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = prefs.getString(_notesKey);
      if (data == null || data.isEmpty) return [];
      final list = jsonDecode(data) as List;
      return list
          .map((item) => NoteItem.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      AppLogger.error('Notlar yuklenemedi', e);
      return [];
    }
  }

  Future<void> saveNotes(List<NoteItem> notes) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final json = jsonEncode(notes.map((n) => n.toJson()).toList());
      await prefs.setString(_notesKey, json);
    } catch (e) {
      AppLogger.error('Notlar kaydedilemedi', e);
      rethrow;
    }
  }
}
