/// Bağımsız Notlar sayfası — Premium kart görünümü.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planner_app/core/constants/app_constants.dart';
import 'package:planner_app/core/theme/app_theme.dart';
import 'package:planner_app/features/notes/presentation/pages/note_editor_page.dart';
import 'package:planner_app/features/planner/domain/entities/planner_entities.dart';
import 'package:planner_app/features/planner/presentation/controllers/planner_providers.dart';

class NotesPage extends ConsumerStatefulWidget {
  const NotesPage({super.key});

  @override
  ConsumerState<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends ConsumerState<NotesPage> {
  final _searchController = TextEditingController();
  String _selectedCategory = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notesAsync = ref.watch(allNotesProvider);
    final searchTerm = ref.watch(noteSearchProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('📒 Notlarım'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(100),
          child: Column(
            children: [
              // Arama çubuğu
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                child: TextField(
                  controller: _searchController,
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.white.withValues(alpha: 0.87) : AppColors.textDark,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Not ara...',
                    hintStyle: TextStyle(
                      color: isDark ? Colors.white38 : AppColors.textLight,
                    ),
                    prefixIcon: const Icon(Icons.search, size: 20),
                    suffixIcon: searchTerm.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              ref.read(noteSearchProvider.notifier).state = '';
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: isDark ? AppColors.agCard : AppColors.paperCream,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                  ),
                  onChanged: (v) {
                    ref.read(noteSearchProvider.notifier).state = v;
                  },
                ),
              ),
              // Kategori bar
              _buildCategoryBar(isDark),
            ],
          ),
        ),
      ),
      body: notesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Hata: $e')),
        data: (notes) {
          final filtered = _filterNotes(notes, searchTerm);
          if (filtered.isEmpty) {
            return _buildEmptyState(isDark, searchTerm.isNotEmpty);
          }
          return _buildNotesGrid(filtered, isDark);
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openEditor(context, null),
        tooltip: 'Yeni Not',
        child: const Icon(Icons.edit_note),
      ),
    );
  }

  Widget _buildCategoryBar(bool isDark) {
    final categories = ['', ...AppConstants.noteCategories];
    return SizedBox(
      height: 36,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(left: 12, right: 12, bottom: 8),
        itemCount: categories.length,
        itemBuilder: (ctx, i) {
          final cat = categories[i];
          final selected = _selectedCategory == cat;
          return GestureDetector(
            onTap: () => setState(() => _selectedCategory = cat),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: AppConstants.animFast),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.agAccent
                    : (isDark ? AppColors.agCard : AppColors.paperCream),
                borderRadius: BorderRadius.circular(16),
                border: selected
                    ? null
                    : Border.all(
                        color: isDark ? AppColors.agBorder : AppColors.paperGrid,
                      ),
              ),
              child: Text(
                cat.isEmpty ? 'Tümü' : cat,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                  color: selected
                      ? Colors.white
                      : (isDark ? Colors.white70 : AppColors.textMedium),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  List<NoteItem> _filterNotes(List<NoteItem> notes, String search) {
    var filtered = [...notes];
    if (_selectedCategory.isNotEmpty) {
      filtered = filtered.where((n) => n.category == _selectedCategory).toList();
    }
    if (search.isNotEmpty) {
      final q = search.toLowerCase();
      filtered = filtered
          .where((n) =>
              n.title.toLowerCase().contains(q) ||
              n.content.toLowerCase().contains(q))
          .toList();
    }
    return filtered;
  }

  Widget _buildEmptyState(bool isDark, bool isSearching) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isSearching ? Icons.search_off : Icons.book_outlined,
            size: 72,
            color: isDark ? AppColors.agBorder : AppColors.paperGrid,
          ),
          const SizedBox(height: 16),
          Text(
            isSearching ? 'Sonuç bulunamadı' : 'Henüz not yok',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white54 : AppColors.textMedium,
            ),
          ),
          if (!isSearching) ...[
            const SizedBox(height: 8),
            Text(
              'İlk notunu oluşturmak için + butonuna tıkla',
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.white38 : AppColors.textLight,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNotesGrid(List<NoteItem> notes, bool isDark) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 80),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 220,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemCount: notes.length,
      itemBuilder: (ctx, i) {
        return _NoteCard(
          note: notes[i],
          isDark: isDark,
          onTap: () => _openEditor(context, notes[i]),
          onDelete: () => ref
              .read(allNotesProvider.notifier)
              .deleteNote(notes[i].id),
        );
      },
    );
  }

  void _openEditor(BuildContext context, NoteItem? existing) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => NoteEditorPage(note: existing),
      ),
    );
  }
}

// ─── Not Kart Widget ────────────────────────────────────

class _NoteCard extends StatelessWidget {
  final NoteItem note;
  final bool isDark;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _NoteCard({
    required this.note,
    required this.isDark,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final accentColor = AppColors.categoryColors[
        note.colorIndex.clamp(0, AppColors.categoryColors.length - 1)];

    return GestureDetector(
      onTap: onTap,
      onLongPress: () => _showDeleteDialog(context),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: AppConstants.animFast),
        decoration: BoxDecoration(
          color: isDark ? AppColors.agCard : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: accentColor.withValues(alpha: 0.4),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: accentColor.withValues(alpha: isDark ? 0.1 : 0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Renk şeridi
            Container(
              height: 5,
              decoration: BoxDecoration(
                color: accentColor,
                borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(12)),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Başlık
                    if (note.title.isNotEmpty) ...[
                      Text(
                        note.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: isDark ? Colors.white.withValues(alpha: 0.90) : AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                    ],
                    // İçerik önizleme
                    Expanded(
                      child: Text(
                        note.preview,
                        maxLines: 5,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.white54 : AppColors.textMedium,
                          height: 1.5,
                        ),
                      ),
                    ),
                    // Alt bilgi
                    Row(
                      children: [
                        Container(
                          width: 8, height: 8,
                          margin: const EdgeInsets.only(right: 4),
                          decoration: BoxDecoration(
                            color: accentColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        Text(
                          note.category,
                          style: TextStyle(
                            fontSize: 10,
                            color: isDark ? Colors.white38 : AppColors.textLight,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          _formatDate(note.updatedAt),
                          style: TextStyle(
                            fontSize: 10,
                            color: isDark ? Colors.white38 : AppColors.textLight,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year.toString().substring(2)}';
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Notu Sil'),
        content:
            const Text('Bu notu silmek istediğinizden emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('İptal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              onDelete();
              Navigator.pop(ctx);
            },
            child: const Text('Sil'),
          ),
        ],
      ),
    );
  }
}
