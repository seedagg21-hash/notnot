/// Scrapbook Sayfası — Fotoğraf kolaj, sticker, serbest düzenleme.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:planner_app/core/theme/app_theme.dart';
import 'package:planner_app/features/planner/domain/entities/notebook_entities.dart';
import 'package:planner_app/features/planner/presentation/controllers/notebook_providers.dart';
import 'package:uuid/uuid.dart';

const _uuidSc = Uuid();
final _picker = ImagePicker();

class ScrapbookPage extends ConsumerStatefulWidget {
  final Notebook notebook;
  final Color coverColor;

  const ScrapbookPage({super.key, required this.notebook, required this.coverColor});

  @override
  ConsumerState<ScrapbookPage> createState() => _ScrapbookPageState();
}

class _ScrapbookPageState extends ConsumerState<ScrapbookPage> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final items = ref.watch(scrapItemsProvider)
        .where((s) => s.notebookId == widget.notebook.id)
        .toList();

    return Scaffold(
      backgroundColor: isDark ? AppColors.agBackground : const Color(0xFFF8F5F0),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 140,
            pinned: true,
            backgroundColor: widget.coverColor,
            iconTheme: const IconThemeData(color: Colors.white),
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              title: Text(
                '🎨 ${widget.notebook.title}',
                style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white,
                  shadows: [Shadow(color: Colors.black38, blurRadius: 4)],
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft, end: Alignment.bottomRight,
                    colors: [widget.coverColor, widget.coverColor.withValues(alpha: 0.7)],
                  ),
                ),
              ),
            ),
          ),
          if (items.isEmpty)
            SliverFillRemaining(child: _buildEmpty(isDark))
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (ctx, i) => _ScrapCard(
                    item: items[i],
                    onTap: () => _openDetail(items[i]),
                    onDelete: () => _delete(items[i].id),
                  ),
                  childCount: items.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.85,
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddSheet,
        icon: const Icon(Icons.add_photo_alternate_outlined),
        label: const Text('Yeni Kolaj'),
        backgroundColor: widget.coverColor,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildEmpty(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100, height: 100,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [
                widget.coverColor.withValues(alpha: 0.15),
                widget.coverColor.withValues(alpha: 0.08),
              ]),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.photo_album_outlined, size: 48, color: widget.coverColor.withValues(alpha: 0.6)),
          ),
          const SizedBox(height: 20),
          Text('Henüz kolaj yok',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700,
              color: isDark ? Colors.white54 : AppColors.textMedium)),
          const SizedBox(height: 8),
          Text('Fotoğraf ekleyerek ilk kolajını oluştur!',
            style: TextStyle(fontSize: 13,
              color: isDark ? Colors.white30 : AppColors.textLight)),
        ],
      ),
    );
  }

  void _openDetail(ScrapItem item) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => ScrapDetailPage(item: item, coverColor: widget.coverColor),
    ));
  }

  void _delete(String id) {
    ref.read(scrapItemsProvider.notifier).delete(id);
  }

  void _showAddSheet() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final titleCtrl = TextEditingController();
        int bgColor = 0;
        final bgColors = [
          Colors.white, const Color(0xFFF8F5F0), const Color(0xFFFCEEF3),
          const Color(0xFFF0F7FF), const Color(0xFF1E1E24), const Color(0xFF0F0F11),
        ];

        return StatefulBuilder(builder: (ctx, setSt) {
          return Container(
            padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.of(ctx).viewInsets.bottom),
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
                Text('Yeni Kolaj Sayfası', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: isDark ? Colors.white : AppColors.textDark)),
                const SizedBox(height: 16),
                TextField(
                  controller: titleCtrl,
                  autofocus: true,
                  style: TextStyle(color: isDark ? Colors.white : AppColors.textDark),
                  decoration: InputDecoration(
                    hintText: 'Sayfa başlığı...',
                    filled: true, fillColor: isDark ? AppColors.agCard : AppColors.paperCream,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Arka Plan', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: isDark ? Colors.white54 : AppColors.textMedium)),
                const SizedBox(height: 8),
                Row(
                  children: List.generate(bgColors.length, (i) {
                    final sel = bgColor == i;
                    return GestureDetector(
                      onTap: () => setSt(() => bgColor = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        width: sel ? 36 : 30, height: sel ? 36 : 30,
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color: bgColors[i], shape: BoxShape.circle,
                          border: Border.all(color: sel ? AppColors.agAccent : Colors.grey.shade300, width: sel ? 2 : 1),
                          boxShadow: sel ? [BoxShadow(color: AppColors.agAccent.withValues(alpha: 0.3), blurRadius: 6)] : null,
                        ),
                        child: sel ? const Icon(Icons.check, size: 16, color: AppColors.agAccent) : null,
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () async {
                      final title = titleCtrl.text.trim().isEmpty ? 'Kolaj' : titleCtrl.text.trim();
                      final item = ScrapItem(
                        id: _uuidSc.v4(),
                        notebookId: widget.notebook.id,
                        title: title,
                        backgroundColorIndex: bgColor,
                        createdAt: DateTime.now(),
                      );
                      await ref.read(scrapItemsProvider.notifier).add(item);
                      if (ctx.mounted) Navigator.pop(ctx);
                      if (mounted) _openDetail(item);
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: widget.coverColor,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Oluştur', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          );
        });
      },
    );
  }
}

// ─── Scrap Kart ──────────────────────────────────────────

class _ScrapCard extends StatelessWidget {
  final ScrapItem item;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _ScrapCard({required this.item, required this.onTap, required this.onDelete});

  static const _bgColors = [
    Colors.white, Color(0xFFF8F5F0), Color(0xFFFCEEF3),
    Color(0xFFF0F7FF), Color(0xFF1E1E24), Color(0xFF0F0F11),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = _bgColors[item.backgroundColorIndex.clamp(0, _bgColors.length - 1)];

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.agCard : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 12, offset: const Offset(0, 4)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Önizleme
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                child: item.imagePaths.isEmpty
                    ? Container(
                        color: bg,
                        child: Center(
                          child: Icon(Icons.photo_album_outlined, size: 48,
                            color: isDark ? Colors.white12 : Colors.black12),
                        ),
                      )
                    : Image.asset(item.imagePaths.first, fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(color: bg,
                          child: const Icon(Icons.image, size: 48, color: Colors.white30))),
              ),
            ),
            // Alt bar
            Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(item.title,
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white.withValues(alpha: 0.9) : AppColors.textDark)),
                  ),
                  Text('${item.imagePaths.length}📷',
                    style: TextStyle(fontSize: 11, color: isDark ? Colors.white30 : AppColors.textLight)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Scrap Detay Sayfası ─────────────────────────────────

class ScrapDetailPage extends ConsumerStatefulWidget {
  final ScrapItem item;
  final Color coverColor;

  const ScrapDetailPage({super.key, required this.item, required this.coverColor});

  @override
  ConsumerState<ScrapDetailPage> createState() => _ScrapDetailPageState();
}

class _ScrapDetailPageState extends ConsumerState<ScrapDetailPage> {
  late ScrapItem _item;

  @override
  void initState() {
    super.initState();
    _item = widget.item;
  }

  static const _bgColors = [
    Colors.white, Color(0xFFF8F5F0), Color(0xFFFCEEF3),
    Color(0xFFF0F7FF), Color(0xFF1E1E24), Color(0xFF0F0F11),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = _bgColors[_item.backgroundColorIndex.clamp(0, _bgColors.length - 1)];

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: widget.coverColor,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(_item.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_photo_alternate_outlined, color: Colors.white),
            tooltip: 'Fotoğraf Ekle',
            onPressed: _addPhoto,
          ),
        ],
      ),
      body: _item.imagePaths.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_photo_alternate_outlined, size: 80,
                    color: isDark ? Colors.white12 : Colors.black12),
                  const SizedBox(height: 16),
                  Text('Fotoğraf ekle', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white38 : AppColors.textLight)),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Galeriden Seç'),
                    style: ElevatedButton.styleFrom(backgroundColor: widget.coverColor, foregroundColor: Colors.white),
                    onPressed: _addPhoto,
                  ),
                ],
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10,
              ),
              itemCount: _item.imagePaths.length,
              itemBuilder: (ctx, i) {
                return Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(_item.imagePaths[i], fit: BoxFit.cover, width: double.infinity, height: double.infinity,
                        errorBuilder: (_, __, ___) => Container(color: Colors.grey.shade200,
                          child: const Icon(Icons.image, size: 40, color: Colors.grey))),
                    ),
                    Positioned(
                      top: 6, right: 6,
                      child: GestureDetector(
                        onTap: () => _removePhoto(i),
                        child: Container(
                          width: 24, height: 24,
                          decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                          child: const Icon(Icons.close, size: 14, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addPhoto,
        backgroundColor: widget.coverColor,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add_photo_alternate_outlined),
      ),
    );
  }

  Future<void> _addPhoto() async {
    try {
      final xfiles = await _picker.pickMultiImage(imageQuality: 80);
      if (xfiles.isEmpty) return;
      final updated = _item.copyWith(
        imagePaths: [..._item.imagePaths, ...xfiles.map((f) => f.path)],
      );
      await ref.read(scrapItemsProvider.notifier).update(updated);
      setState(() => _item = updated);
    } catch (_) {}
  }

  Future<void> _removePhoto(int index) async {
    final paths = [..._item.imagePaths];
    paths.removeAt(index);
    final updated = _item.copyWith(imagePaths: paths);
    await ref.read(scrapItemsProvider.notifier).update(updated);
    setState(() => _item = updated);
  }
}
