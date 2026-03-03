/// Defter Detay Sayfası — Not Defteri, Ajanda veya Scrapbook içeriğini gösterir.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planner_app/core/theme/app_theme.dart';
import 'package:planner_app/features/planner/domain/entities/notebook_entities.dart';
import 'package:planner_app/features/planner/domain/entities/planner_entities.dart';
import 'package:planner_app/features/planner/presentation/controllers/planner_providers.dart';
import 'package:planner_app/features/notes/presentation/pages/note_editor_page.dart';
import 'package:planner_app/features/library/presentation/pages/scrapbook_page.dart';
import 'package:planner_app/features/planner/presentation/pages/planner_page_view.dart';



class NotebookDetailPage extends ConsumerStatefulWidget {
  final Notebook notebook;
  const NotebookDetailPage({super.key, required this.notebook});

  @override
  ConsumerState<NotebookDetailPage> createState() => _NotebookDetailPageState();
}

class _NotebookDetailPageState extends ConsumerState<NotebookDetailPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  String _search = '';

  static const List<Color> _coverColors = [
    Color(0xFF7C3AED), Color(0xFF0EA5E9), Color(0xFF10B981),
    Color(0xFFEF4444), Color(0xFFF59E0B), Color(0xFFEC4899),
    Color(0xFF6366F1), Color(0xFF14B8A6), Color(0xFFD4AF37),
    Color(0xFF8B5CF6), Color(0xFFFF6B6B), Color(0xFF4CAF50),
  ];

  @override
  void initState() {
    super.initState();
    final tabCount = widget.notebook.type == NotebookType.scrapbook ? 1 : 2;
    _tabCtrl = TabController(length: tabCount, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  Color get _coverColor =>
      _coverColors[widget.notebook.coverColorIndex % _coverColors.length];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final nb = widget.notebook;

    if (nb.type == NotebookType.scrapbook) {
      return ScrapbookPage(notebook: nb, coverColor: _coverColor);
    }

    if (nb.type == NotebookType.planner) {
      return const PlannerPageView();
    }

    // Not Defteri
    return Scaffold(
      backgroundColor: isDark ? AppColors.agBackground : const Color(0xFFF8F5F0),
      body: CustomScrollView(
        slivers: [
          _buildSliverHeader(isDark, nb),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: _buildSearchBar(isDark),
            ),
          ),
          _buildNotesList(isDark),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openNoteEditor(null),
        backgroundColor: _coverColor,
        foregroundColor: Colors.white,
        child: const Icon(Icons.edit_note),
      ),
    );
  }

  Widget _buildSliverHeader(bool isDark, Notebook nb) {
    return SliverAppBar(
      expandedHeight: 160,
      pinned: true,
      backgroundColor: _coverColor,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        title: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(nb.coverEmoji ?? nb.type.emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                nb.title,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  shadows: [Shadow(color: Colors.black38, blurRadius: 4)],
                ),
              ),
            ),
          ],
        ),
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [_coverColor, _coverColor.withValues(alpha: 0.7)],
            ),
          ),
          child: Stack(
            children: [
              Positioned(top: 20, right: -20,
                child: Container(width: 120, height: 120,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.07),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Positioned(top: 60, right: 40,
                child: Container(width: 60, height: 60,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      iconTheme: const IconThemeData(color: Colors.white),
    );
  }

  Widget _buildSearchBar(bool isDark) {
    return TextField(
      onChanged: (v) => setState(() => _search = v),
      style: TextStyle(color: isDark ? Colors.white : AppColors.textDark),
      decoration: InputDecoration(
        hintText: 'Not ara...',
        hintStyle: TextStyle(color: isDark ? Colors.white30 : AppColors.textLight),
        prefixIcon: const Icon(Icons.search, size: 20),
        filled: true,
        fillColor: isDark ? AppColors.agCard : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
    );
  }

  Widget _buildNotesList(bool isDark) {
    final notesAsync = ref.watch(allNotesProvider);
    return notesAsync.when(
      loading: () => const SliverFillRemaining(child: Center(child: CircularProgressIndicator())),
      error: (e, _) => SliverFillRemaining(child: Center(child: Text('Hata: $e'))),
      data: (notes) {
        var filtered = notes.where((n) => n.notebookId == widget.notebook.id).toList();
        if (_search.isNotEmpty) {
          final q = _search.toLowerCase();
          filtered = filtered.where((n) =>
              n.title.toLowerCase().contains(q) || n.content.toLowerCase().contains(q)).toList();
        }
        if (filtered.isEmpty) {
          return SliverFillRemaining(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.note_add_outlined, size: 64,
                    color: isDark ? AppColors.agBorder : AppColors.paperGrid),
                  const SizedBox(height: 16),
                  Text('Henüz not yok',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white38 : AppColors.textLight)),
                  const SizedBox(height: 8),
                  Text('İlk notunu oluşturmak için + butonuna tıkla',
                    style: TextStyle(fontSize: 13,
                      color: isDark ? Colors.white24 : AppColors.textLight)),
                ],
              ),
            ),
          );
        }
        return SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (ctx, i) => _NoteListTile(
                note: filtered[i],
                coverColor: _coverColor,
                onTap: () => _openNoteEditor(filtered[i]),
                onDelete: () => ref.read(allNotesProvider.notifier).deleteNote(filtered[i].id),
              ),
              childCount: filtered.length,
            ),
          ),
        );
      },
    );
  }

  void _openNoteEditor(NoteItem? existing) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => NoteEditorPage(
        note: existing,
        notebookId: widget.notebook.id,
        accentColor: _coverColor,
      ),
    ));
  }
}

// ─── Not Liste Tile ──────────────────────────────────────

class _NoteListTile extends StatelessWidget {
  final NoteItem note;
  final Color coverColor;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _NoteListTile({
    required this.note,
    required this.coverColor,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final noteColor = AppColors.categoryColors[note.colorIndex.clamp(0, AppColors.categoryColors.length - 1)];

    return GestureDetector(
      onTap: onTap,
      onLongPress: () => _confirmDelete(context),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: isDark ? AppColors.agCard : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: noteColor.withValues(alpha: 0.3),
          ),
          boxShadow: [
            BoxShadow(
              color: noteColor.withValues(alpha: isDark ? 0.08 : 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Renk şeridi
            Container(
              width: 5,
              height: 70,
              decoration: BoxDecoration(
                color: noteColor,
                borderRadius: const BorderRadius.horizontal(left: Radius.circular(14)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (note.title.isNotEmpty)
                      Text(note.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: isDark ? Colors.white.withValues(alpha: 0.9) : AppColors.textDark,
                        ),
                      ),
                    const SizedBox(height: 3),
                    Text(note.preview,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.white38 : AppColors.textLight,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _fmt(note.updatedAt),
                      style: TextStyle(fontSize: 10,
                        color: isDark ? Colors.white24 : AppColors.textLight),
                    ),
                  ],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: Icon(Icons.chevron_right, size: 18, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  String _fmt(DateTime d) =>
      '${d.day}/${d.month}/${d.year.toString().substring(2)} ${d.hour.toString().padLeft(2,'0')}:${d.minute.toString().padLeft(2,'0')}';

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Notu Sil'),
        content: const Text('Bu notu silmek istediğinizden emin misiniz?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('İptal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () { onDelete(); Navigator.pop(ctx); },
            child: const Text('Sil'),
          ),
        ],
      ),
    );
  }
}
