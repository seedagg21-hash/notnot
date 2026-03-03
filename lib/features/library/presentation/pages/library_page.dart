/// Kütüphane sayfası — favoriler, arama, kağıt tipi filtresi.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planner_app/core/utils/date_utils.dart';
import 'package:planner_app/features/planner/domain/entities/planner_entities.dart';
import 'package:planner_app/features/planner/presentation/controllers/planner_providers.dart';
import 'package:planner_app/features/editor/presentation/pages/editor_page.dart';

class LibraryPage extends ConsumerStatefulWidget {
  const LibraryPage({super.key});
  @override
  ConsumerState<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends ConsumerState<LibraryPage> with SingleTickerProviderStateMixin {
  String _search = '';
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = ref.watch(allPagesProvider);
    final favorites = ref.watch(favoritesProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('📚 Kütüphane'),
        bottom: TabBar(controller: _tabController, tabs: const [
          Tab(text: 'Tümü'),
          Tab(icon: Icon(Icons.star, size: 18), text: 'Favoriler'),
        ]),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Tarih ile ara...', prefixIcon: const Icon(Icons.search),
                filled: true, fillColor: theme.colorScheme.surface,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
              onChanged: (v) => setState(() => _search = v),
            ),
          ),
          Expanded(
            child: TabBarView(controller: _tabController, children: [
              _buildList(pages, favorites, false),
              _buildList(pages, favorites, true),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildList(AsyncValue<List<PlannerPage>> pages, Set<String> favorites, bool onlyFavorites) {
    final theme = Theme.of(context);
    return pages.when(
      data: (list) {
        var filtered = list.where((p) {
          if (_search.isNotEmpty && !p.dateKey.contains(_search)) return false;
          if (onlyFavorites && !favorites.contains(p.id)) return false;
          return true;
        }).toList();

        if (filtered.isEmpty) {
          return Center(
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(onlyFavorites ? Icons.star_border : Icons.library_books_outlined, size: 64, color: theme.colorScheme.onSurface.withValues(alpha: 0.2)),
              const SizedBox(height: 16),
              Text(onlyFavorites ? 'Henüz favori sayfa yok' : 'Henüz sayfa yok\nAjanda\'dan başlayın!',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.5))),
            ]),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          itemCount: filtered.length,
          itemBuilder: (_, i) {
            final page = filtered[i];
            final isFav = favorites.contains(page.id);
            return _PageCard(
              page: page, isFavorite: isFav,
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => EditorPage(page: page))),
              onDelete: () => _delete(page),
              onToggleFavorite: () => ref.read(favoritesProvider.notifier).toggle(page.id),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Hata: $e')),
    );
  }

  void _delete(PlannerPage page) async {
    final confirm = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Sayfayı Sil'),
      content: Text('${page.dateKey} silinsin mi?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('İptal')),
        FilledButton(style: FilledButton.styleFrom(backgroundColor: Colors.red), onPressed: () => Navigator.pop(ctx, true), child: const Text('Sil')),
      ],
    ));
    if (confirm == true) ref.read(allPagesProvider.notifier).removePage(page.id);
  }
}

class _PageCard extends StatelessWidget {
  final PlannerPage page;
  final bool isFavorite;
  final VoidCallback onTap, onDelete, onToggleFavorite;

  const _PageCard({required this.page, required this.isFavorite, required this.onTap, required this.onDelete, required this.onToggleFavorite});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final date = DateUtils2.fromKey(page.dateKey);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: 48, height: 48,
          decoration: BoxDecoration(color: theme.colorScheme.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text('${date.day}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: theme.colorScheme.primary)),
            Text(DateUtils2.toShort(date).split(' ').last, style: TextStyle(fontSize: 10, color: theme.colorScheme.primary)),
          ]),
        ),
        title: Row(children: [
          Text(DateUtils2.toDisplay(date), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          const SizedBox(width: 6),
          _paperBadge(page.paperType, theme),
        ]),
        subtitle: Text(
          '${page.strokes.length} çizim • ${page.textItems.length} metin • ${page.todoItems.length} görev',
          style: TextStyle(fontSize: 12, color: theme.colorScheme.onSurface.withValues(alpha: 0.5)),
        ),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          IconButton(icon: Icon(isFavorite ? Icons.star : Icons.star_border, color: isFavorite ? Colors.amber : null, size: 20), onPressed: onToggleFavorite),
          IconButton(icon: const Icon(Icons.delete_outline, size: 20), onPressed: onDelete, color: Colors.red.withValues(alpha: 0.6)),
        ]),
      ),
    );
  }

  Widget _paperBadge(PaperType type, ThemeData theme) {
    String label;
    switch (type) {
      case PaperType.blank: label = 'Boş';
      case PaperType.lined: label = 'Çizgili';
      case PaperType.dotGrid: label = 'Noktalı';
      case PaperType.squareGrid: label = 'Kareli';
      case PaperType.cornell: label = 'Cornell';
      case PaperType.todoList: label = 'To-Do';
      case PaperType.meetingNotes: label = 'Toplantı';
      case PaperType.weeklyPlan: label = 'Haftalık';
      case PaperType.dailyPlan: label = 'Günlük';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: theme.colorScheme.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
      child: Text(label, style: TextStyle(fontSize: 10, color: theme.colorScheme.primary)),
    );
  }
}
