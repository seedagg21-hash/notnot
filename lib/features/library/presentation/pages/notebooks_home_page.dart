/// Defterhane Ana Sayfası — Kitaplık/Pinterest tarzı defter görünümü.
/// Defter ekleme, çoğaltma, silme, tür filtresi.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planner_app/core/theme/app_theme.dart';
import 'package:planner_app/features/planner/domain/entities/notebook_entities.dart';
import 'package:planner_app/features/planner/presentation/controllers/notebook_providers.dart';
import 'package:planner_app/features/library/presentation/pages/notebook_detail_page.dart';

class NotebooksHomePage extends ConsumerStatefulWidget {
  const NotebooksHomePage({super.key});

  @override
  ConsumerState<NotebooksHomePage> createState() => _NotebooksHomePageState();
}

class _NotebooksHomePageState extends ConsumerState<NotebooksHomePage> {
  NotebookType? _filterType;

  static const List<Color> _coverColors = [
    Color(0xFF7C3AED), Color(0xFF0EA5E9), Color(0xFF10B981),
    Color(0xFFEF4444), Color(0xFFF59E0B), Color(0xFFEC4899),
    Color(0xFF6366F1), Color(0xFF14B8A6), Color(0xFFD4AF37),
    Color(0xFF8B5CF6), Color(0xFFFF6B6B), Color(0xFF4CAF50),
  ];

  @override
  Widget build(BuildContext context) {
    final notebooks = ref.watch(notebooksProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final filtered = _filterType == null
        ? notebooks
        : notebooks.where((n) => n.type == _filterType).toList();

    return Scaffold(
      backgroundColor: isDark ? AppColors.agBackground : const Color(0xFFF8F5F0),
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(isDark),
          SliverToBoxAdapter(child: _buildTypeFilter(isDark)),
          if (filtered.isEmpty)
            SliverFillRemaining(child: _buildEmpty(isDark))
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (ctx, i) => _NotebookCard(
                    notebook: filtered[i],
                    coverColor: _coverColors[filtered[i].coverColorIndex % _coverColors.length],
                    onTap: () => _openNotebook(filtered[i]),
                    onDuplicate: () => ref.read(notebooksProvider.notifier).duplicateNotebook(filtered[i].id),
                    onDelete: () => _confirmDelete(filtered[i]),
                    onEdit: () => _showEditSheet(filtered[i]),
                  ),
                  childCount: filtered.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.65,
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddSheet(),
        icon: const Icon(Icons.add),
        label: const Text('Yeni Defter'),
        backgroundColor: AppColors.agAccent,
        foregroundColor: Colors.white,
        elevation: 6,
      ),
    );
  }

  Widget _buildSliverAppBar(bool isDark) {
    return SliverAppBar(
      expandedHeight: 120,
      pinned: true,
      backgroundColor: isDark ? AppColors.agBackground : const Color(0xFFF8F5F0),
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
        title: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.agAccent, AppColors.agAccentLight],
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.auto_stories, size: 14, color: Colors.white),
            ),
            const SizedBox(width: 8),
            Text(
              'Defterlerim',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: isDark ? Colors.white : AppColors.textDark,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeFilter(bool isDark) {
    final types = [null, ...NotebookType.values];
    return SizedBox(
      height: 44,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: types.length,
        itemBuilder: (ctx, i) {
          final type = types[i];
          final selected = _filterType == type;
          final label = type == null ? 'Tümü' : '${type.emoji} ${type.label}';
          return GestureDetector(
            onTap: () => setState(() => _filterType = type),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8, bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.agAccent
                    : (isDark ? AppColors.agCard : Colors.white),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: selected
                      ? AppColors.agAccent
                      : (isDark ? AppColors.agBorder : AppColors.paperGrid),
                ),
                boxShadow: selected
                    ? [BoxShadow(color: AppColors.agAccent.withValues(alpha: 0.3), blurRadius: 8)]
                    : null,
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected
                      ? Colors.white
                      : (isDark ? Colors.white60 : AppColors.textMedium),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmpty(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [AppColors.agAccent.withValues(alpha: 0.15), AppColors.agAccentLight.withValues(alpha: 0.1)]),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.book_outlined, size: 48, color: AppColors.agAccent.withValues(alpha: 0.6)),
          ),
          const SizedBox(height: 20),
          Text(
            'Henüz defter yok',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white54 : AppColors.textMedium,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Yeni bir defter oluşturmak için\n+ butonuna tıklayın',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: isDark ? Colors.white30 : AppColors.textLight,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  void _openNotebook(Notebook nb) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => NotebookDetailPage(notebook: nb),
    ));
  }

  void _showAddSheet() {
    _showNotebookSheet(null);
  }

  void _showEditSheet(Notebook nb) {
    _showNotebookSheet(nb);
  }

  void _showNotebookSheet(Notebook? existing) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _NotebookFormSheet(
        existing: existing,
        onSave: (title, type, colorIdx, emoji) async {
          if (existing == null) {
            await ref.read(notebooksProvider.notifier).addNotebook(
              title: title,
              type: type,
              coverColorIndex: colorIdx,
              coverEmoji: emoji,
            );
          } else {
            await ref.read(notebooksProvider.notifier).updateNotebook(
              existing.copyWith(title: title, type: type, coverColorIndex: colorIdx, coverEmoji: emoji),
            );
          }
        },
      ),
    );
  }

  void _confirmDelete(Notebook nb) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Defteri Sil'),
        content: Text('"${nb.title}" silinsin mi? İçindeki tüm notlar kaybolur.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('İptal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      ref.read(notebooksProvider.notifier).deleteNotebook(nb.id);
    }
  }
}

// ─── Defter Kart Widget ──────────────────────────────────

class _NotebookCard extends StatelessWidget {
  final Notebook notebook;
  final Color coverColor;
  final VoidCallback onTap;
  final VoidCallback onDuplicate;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const _NotebookCard({
    required this.notebook,
    required this.coverColor,
    required this.onTap,
    required this.onDuplicate,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      onLongPress: () => _showMenu(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Kitap kapağı
          Expanded(
            child: Stack(
              children: [
                // Kapak gövdesi
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: coverColor,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: coverColor.withValues(alpha: 0.45),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                      const BoxShadow(
                        color: Colors.black26,
                        blurRadius: 4,
                        offset: Offset(2, 2),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      // Sol kenar (cilt efekti)
                      Positioned(
                        left: 0, top: 0, bottom: 0,
                        child: Container(
                          width: 14,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.18),
                            borderRadius: const BorderRadius.horizontal(left: Radius.circular(14)),
                          ),
                        ),
                      ),
                      // Dekoratif çizgiler
                      Positioned(
                        top: 20, left: 24, right: 16,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(height: 1.5, color: Colors.white.withValues(alpha: 0.2), margin: const EdgeInsets.only(bottom: 6)),
                            Container(height: 1.5, color: Colors.white.withValues(alpha: 0.15), margin: const EdgeInsets.only(bottom: 6)),
                            Container(height: 1.5, width: 60, color: Colors.white.withValues(alpha: 0.1)),
                          ],
                        ),
                      ),
                      // Emoji & başlık
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              notebook.coverEmoji ?? notebook.type.emoji,
                              style: const TextStyle(fontSize: 38),
                            ),
                            const SizedBox(height: 10),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: Text(
                                notebook.title,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                  shadows: [Shadow(color: Colors.black38, blurRadius: 4)],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Tür etiketi
                      Positioned(
                        bottom: 10, right: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            notebook.type.label,
                            style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Menü butonu
                Positioned(
                  top: 6, right: 6,
                  child: GestureDetector(
                    onTap: () => _showMenu(context),
                    child: Container(
                      width: 28, height: 28,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.25),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.more_horiz, size: 16, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Alt bilgi
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Text(
              notebook.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white.withValues(alpha: 0.9) : AppColors.textDark,
              ),
            ),
          ),
          Text(
            '${notebook.pageCount} sayfa',
            style: TextStyle(
              fontSize: 11,
              color: isDark ? Colors.white30 : AppColors.textLight,
            ),
          ),
        ],
      ),
    );
  }

  void _showMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Container(
          margin: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDark ? AppColors.agSurface : Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: isDark ? AppColors.agBorder : AppColors.paperGrid, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 8),
              ListTile(
                leading: const Icon(Icons.open_in_new),
                title: const Text('Aç'),
                onTap: () { Navigator.pop(ctx); onTap(); },
              ),
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: const Text('Düzenle'),
                onTap: () { Navigator.pop(ctx); onEdit(); },
              ),
              ListTile(
                leading: const Icon(Icons.copy_outlined),
                title: const Text('Çoğalt'),
                onTap: () { Navigator.pop(ctx); onDuplicate(); },
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: const Text('Sil', style: TextStyle(color: Colors.red)),
                onTap: () { Navigator.pop(ctx); onDelete(); },
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }
}

// ─── Defter Ekleme/Düzenleme Sheet ───────────────────────

class _NotebookFormSheet extends StatefulWidget {
  final Notebook? existing;
  final Future<void> Function(String title, NotebookType type, int colorIdx, String? emoji) onSave;

  const _NotebookFormSheet({this.existing, required this.onSave});

  @override
  State<_NotebookFormSheet> createState() => _NotebookFormSheetState();
}

class _NotebookFormSheetState extends State<_NotebookFormSheet> {
  late TextEditingController _titleCtrl;
  NotebookType _type = NotebookType.notebook;
  int _colorIdx = 0;
  bool _saving = false;

  static const List<Color> _colors = [
    Color(0xFF7C3AED), Color(0xFF0EA5E9), Color(0xFF10B981),
    Color(0xFFEF4444), Color(0xFFF59E0B), Color(0xFFEC4899),
    Color(0xFF6366F1), Color(0xFF14B8A6), Color(0xFFD4AF37),
    Color(0xFF8B5CF6), Color(0xFFFF6B6B), Color(0xFF4CAF50),
  ];

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.existing?.title ?? '');
    _type = widget.existing?.type ?? NotebookType.notebook;
    _colorIdx = widget.existing?.coverColorIndex ?? 0;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottom),
      decoration: BoxDecoration(
        color: isDark ? AppColors.agSurface : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: Container(width: 40, height: 4,
            decoration: BoxDecoration(color: isDark ? AppColors.agBorder : AppColors.paperGrid, borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 16),
          Text(
            widget.existing == null ? 'Yeni Defter' : 'Defteri Düzenle',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : AppColors.textDark),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _titleCtrl,
            autofocus: true,
            style: TextStyle(color: isDark ? Colors.white : AppColors.textDark, fontSize: 16, fontWeight: FontWeight.w600),
            decoration: InputDecoration(
              hintText: 'Defter adı...',
              hintStyle: TextStyle(color: isDark ? Colors.white30 : AppColors.textLight),
              filled: true,
              fillColor: isDark ? AppColors.agCard : AppColors.paperCream,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
          const SizedBox(height: 16),
          Text('Tür', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: isDark ? Colors.white54 : AppColors.textMedium)),
          const SizedBox(height: 8),
          Row(
            children: NotebookType.values.map((t) {
              final sel = _type == t;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _type = t),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: sel ? AppColors.agAccent : (isDark ? AppColors.agCard : AppColors.paperCream),
                      borderRadius: BorderRadius.circular(10),
                      border: sel ? null : Border.all(color: isDark ? AppColors.agBorder : AppColors.paperGrid),
                    ),
                    child: Column(
                      children: [
                        Text(t.emoji, style: const TextStyle(fontSize: 20)),
                        const SizedBox(height: 4),
                        Text(t.label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600,
                          color: sel ? Colors.white : (isDark ? Colors.white54 : AppColors.textMedium))),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Text('Kapak Rengi', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: isDark ? Colors.white54 : AppColors.textMedium)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8, runSpacing: 8,
            children: List.generate(_colors.length, (i) {
              final sel = i == _colorIdx;
              return GestureDetector(
                onTap: () => setState(() => _colorIdx = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: sel ? 36 : 30, height: sel ? 36 : 30,
                  decoration: BoxDecoration(
                    color: _colors[i], shape: BoxShape.circle,
                    border: sel ? Border.all(color: Colors.white, width: 2.5) : null,
                    boxShadow: sel ? [BoxShadow(color: _colors[i].withValues(alpha: 0.5), blurRadius: 8)] : null,
                  ),
                  child: sel ? const Icon(Icons.check, size: 16, color: Colors.white) : null,
                ),
              );
            }),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.agAccent,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: _saving
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text(widget.existing == null ? 'Oluştur' : 'Kaydet',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    if (_titleCtrl.text.trim().isEmpty) return;
    setState(() => _saving = true);
    await widget.onSave(_titleCtrl.text.trim(), _type, _colorIdx, null);
    if (mounted) Navigator.pop(context);
  }
}
