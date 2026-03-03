/// Notebook provider'ları — Defter listesi yönetimi.
library;

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:planner_app/features/planner/domain/entities/notebook_entities.dart';

const _uuidNb = Uuid();

// ─── Notebook Provider ───────────────────────────────────

final notebooksProvider = StateNotifierProvider<NotebooksNotifier, List<Notebook>>((ref) {
  return NotebooksNotifier();
});

class NotebooksNotifier extends StateNotifier<List<Notebook>> {
  NotebooksNotifier() : super([]) { _load(); }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('notebooks');
    if (raw != null) {
      try {
        final List<dynamic> list = jsonDecode(raw);
        state = list.map((e) => Notebook.fromJson(e as Map<String, dynamic>)).toList();
      } catch (_) {
        state = [];
      }
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('notebooks', jsonEncode(state.map((n) => n.toJson()).toList()));
  }

  Future<Notebook> addNotebook({
    required String title,
    required NotebookType type,
    int coverColorIndex = 0,
    String? coverEmoji,
  }) async {
    final now = DateTime.now();
    final nb = Notebook(
      id: _uuidNb.v4(),
      title: title,
      type: type,
      coverColorIndex: coverColorIndex,
      coverEmoji: coverEmoji,
      createdAt: now,
      updatedAt: now,
    );
    state = [...state, nb];
    await _save();
    return nb;
  }

  Future<void> updateNotebook(Notebook nb) async {
    state = state.map((n) => n.id == nb.id ? nb : n).toList();
    await _save();
  }

  Future<void> deleteNotebook(String id) async {
    state = state.where((n) => n.id != id).toList();
    await _save();
  }

  Future<void> duplicateNotebook(String id) async {
    final original = state.firstWhere((n) => n.id == id);
    final now = DateTime.now();
    final copy = original.copyWith(
      id: _uuidNb.v4(),
      title: '${original.title} (Kopya)',
      createdAt: now,
      updatedAt: now,
    );
    state = [...state, copy];
    await _save();
  }
}

// ─── Aktif Defter Provider ───────────────────────────────

final activeNotebookProvider = StateProvider<String?>((ref) => null);

// ─── Onboarding Provider ────────────────────────────────

final hasSeenOnboardingProvider = StateNotifierProvider<OnboardingNotifier, bool>((ref) {
  return OnboardingNotifier();
});

class OnboardingNotifier extends StateNotifier<bool> {
  OnboardingNotifier() : super(false) { _load(); }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool('hasSeenOnboarding') ?? false;
  }

  Future<void> markSeen() async {
    state = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hasSeenOnboarding', true);
  }
}

// ─── Uygulama Accent Rengi Provider ─────────────────────

final accentColorProvider = StateNotifierProvider<AccentColorNotifier, Color>((ref) {
  return AccentColorNotifier();
});

class AccentColorNotifier extends StateNotifier<Color> {
  static const _defaultColor = Color(0xFF7C3AED); // Antigravity mor

  AccentColorNotifier() : super(_defaultColor) { _load(); }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final colorValue = prefs.getInt('accentColor');
    if (colorValue != null) state = Color(colorValue);
  }

  Future<void> setColor(Color color) async {
    state = color;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('accentColor', color.toARGB32());
  }

  Future<void> reset() async {
    state = _defaultColor;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('accentColor');
  }
}

// ─── Scrapbook Provider ──────────────────────────────────

final scrapItemsProvider = StateNotifierProvider<ScrapNotifier, List<ScrapItem>>((ref) {
  return ScrapNotifier();
});

class ScrapNotifier extends StateNotifier<List<ScrapItem>> {
  ScrapNotifier() : super([]) { _load(); }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('scrapItems');
    if (raw != null) {
      try {
        final List<dynamic> list = jsonDecode(raw);
        state = list.map((e) => ScrapItem.fromJson(e as Map<String, dynamic>)).toList();
      } catch (_) {
        state = [];
      }
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('scrapItems', jsonEncode(state.map((s) => s.toJson()).toList()));
  }

  Future<void> add(ScrapItem item) async {
    state = [...state, item];
    await _save();
  }

  Future<void> update(ScrapItem item) async {
    state = state.map((s) => s.id == item.id ? item : s).toList();
    await _save();
  }

  Future<void> delete(String id) async {
    state = state.where((s) => s.id != id).toList();
    await _save();
  }

  List<ScrapItem> forNotebook(String notebookId) =>
      state.where((s) => s.notebookId == notebookId).toList();
}
