/// Bağımsız To-Do List sayfası — Premium Antigravity tasarımı.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planner_app/core/constants/app_constants.dart';
import 'package:planner_app/core/theme/app_theme.dart';
import 'package:planner_app/features/planner/domain/entities/planner_entities.dart';
import 'package:planner_app/features/planner/presentation/controllers/planner_providers.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

class TodoPage extends ConsumerStatefulWidget {
  const TodoPage({super.key});

  @override
  ConsumerState<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends ConsumerState<TodoPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedCategory = '';
  bool _showCompleted = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final todosAsync = ref.watch(globalTodoListProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('✅ Yapılacaklar'),
        actions: [
          // Tamamlananları göster/gizle
          IconButton(
            icon: Icon(
              _showCompleted ? Icons.visibility : Icons.visibility_off,
              size: 20,
            ),
            tooltip: _showCompleted ? 'Tamamlananları Gizle' : 'Tamamlananları Göster',
            onPressed: () => setState(() => _showCompleted = !_showCompleted),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(40),
          child: _buildCategoryBar(isDark),
        ),
      ),
      body: todosAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Hata: $e')),
        data: (todos) {
          final filtered = _filterTodos(todos);
          if (filtered.isEmpty) {
            return _buildEmptyState(isDark);
          }
          return _buildTodoList(filtered, isDark);
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTodoSheet(context),
        tooltip: 'Yeni Görev',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildCategoryBar(bool isDark) {
    final categories = ['', ...AppConstants.todoCategories];
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        itemCount: categories.length,
        itemBuilder: (ctx, i) {
          final cat = categories[i];
          final selected = _selectedCategory == cat;
          return GestureDetector(
            onTap: () => setState(() => _selectedCategory = cat),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: AppConstants.animFast),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.agAccent
                    : (isDark
                        ? AppColors.agCard
                        : AppColors.paperCream),
                borderRadius: BorderRadius.circular(20),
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
                      : (isDark
                          ? Colors.white70
                          : AppColors.textMedium),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  List<TodoItem> _filterTodos(List<TodoItem> todos) {
    var filtered = todos.where((t) => t.isStandalone).toList();
    if (_selectedCategory.isNotEmpty) {
      filtered = filtered.where((t) => t.category == _selectedCategory).toList();
    }
    if (!_showCompleted) {
      filtered = filtered.where((t) => !t.isCompleted).toList();
    }
    // Önce tamamlanmayanlar, sonra tamamlananlar
    filtered.sort((a, b) {
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }
      // Önceliğe göre sırala
      return a.priority.index.compareTo(b.priority.index);
    });
    return filtered;
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.check_circle_outline,
            size: 72,
            color: isDark ? AppColors.agBorder : AppColors.paperGrid,
          ),
          const SizedBox(height: 16),
          Text(
            'Görev yok!',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white54 : AppColors.textMedium,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Yeni bir görev eklemek için + butonuna tıkla',
            style: TextStyle(
              fontSize: 14,
              color: isDark ? Colors.white38 : AppColors.textLight,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTodoList(List<TodoItem> todos, bool isDark) {
    // Özet istatistikler
    final total = todos.length;
    final completed = todos.where((t) => t.isCompleted).length;

    return Column(
      children: [
        // Özet bar
        _buildProgressBar(total, completed, isDark),
        // Liste
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 80),
            itemCount: todos.length,
            itemBuilder: (ctx, i) {
              return _TodoCard(
                item: todos[i],
                onToggle: () => ref
                    .read(globalTodoListProvider.notifier)
                    .toggleComplete(todos[i].id),
                onDelete: () => ref
                    .read(globalTodoListProvider.notifier)
                    .deleteTodo(todos[i].id),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildProgressBar(int total, int completed, bool isDark) {
    final progress = total == 0 ? 0.0 : completed / total;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.agCard : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.agBorder : AppColors.paperGrid,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$completed / $total tamamlandı',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white70 : AppColors.textDark,
                ),
              ),
              Text(
                '${(progress * 100).toInt()}%',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.agAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor:
                  isDark ? AppColors.agBorder : AppColors.paperGrid,
              valueColor: const AlwaysStoppedAnimation(AppColors.agAccent),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  void _showAddTodoSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _AddTodoSheet(
        onAdd: (item) {
          ref.read(globalTodoListProvider.notifier).addTodo(item);
        },
      ),
    );
  }
}

// ─── Todo Kart Widget ───────────────────────────────────

class _TodoCard extends StatelessWidget {
  final TodoItem item;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const _TodoCard({
    required this.item,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final priorityColor = _priorityColor(item.priority);

    return Dismissible(
      key: Key(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.red),
      ),
      onDismissed: (_) => onDelete(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: AppConstants.animNormal),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: isDark ? AppColors.agCard : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: item.isCompleted
                ? (isDark ? AppColors.agBorder : AppColors.paperGrid)
                : priorityColor.withValues(alpha: 0.3),
          ),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          leading: GestureDetector(
            onTap: onToggle,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: AppConstants.animFast),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: item.isCompleted
                    ? AppColors.agAccent
                    : Colors.transparent,
                border: Border.all(
                  color: item.isCompleted
                      ? AppColors.agAccent
                      : priorityColor,
                  width: 2,
                ),
              ),
              child: item.isCompleted
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : null,
            ),
          ),
          title: Text(
            item.text,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              decoration: item.isCompleted
                  ? TextDecoration.lineThrough
                  : null,
              color: item.isCompleted
                  ? (isDark ? Colors.white38 : AppColors.textLight)
                  : (isDark ? Colors.white.withValues(alpha: 0.87) : AppColors.textDark),
            ),
          ),
          subtitle: Row(
            children: [
              _PriorityBadge(priority: item.priority),
              if (item.category.isNotEmpty) ...[
                const SizedBox(width: 6),
                _CategoryBadge(category: item.category, isDark: isDark),
              ],
              if (item.dueDate != null) ...[
                const SizedBox(width: 6),
                Icon(Icons.schedule, size: 12,
                    color: isDark ? Colors.white38 : AppColors.textLight),
                const SizedBox(width: 2),
                Text(
                  _formatDate(item.dueDate!),
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? Colors.white38 : AppColors.textLight,
                  ),
                ),
              ],
            ],
          ),
          trailing: Container(
            width: 4,
            height: 40,
            decoration: BoxDecoration(
              color: priorityColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ),
    );
  }

  Color _priorityColor(TodoPriority p) {
    switch (p) {
      case TodoPriority.yuksek: return AppColors.priorityHigh;
      case TodoPriority.orta:   return AppColors.priorityMedium;
      case TodoPriority.dusuk:  return AppColors.priorityLow;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}';
  }
}

class _PriorityBadge extends StatelessWidget {
  final TodoPriority priority;
  const _PriorityBadge({required this.priority});

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (priority) {
      TodoPriority.yuksek => ('Yüksek', AppColors.priorityHigh),
      TodoPriority.orta   => ('Orta',   AppColors.priorityMedium),
      TodoPriority.dusuk  => ('Düşük',  AppColors.priorityLow),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _CategoryBadge extends StatelessWidget {
  final String category;
  final bool isDark;
  const _CategoryBadge({required this.category, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: isDark ? AppColors.agBorder : AppColors.paperGrid,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        category,
        style: TextStyle(
          fontSize: 10,
          color: isDark ? Colors.white54 : AppColors.textMedium,
        ),
      ),
    );
  }
}

// ─── Görev Ekleme Bottom Sheet ──────────────────────────

class _AddTodoSheet extends StatefulWidget {
  final void Function(TodoItem) onAdd;
  const _AddTodoSheet({required this.onAdd});

  @override
  State<_AddTodoSheet> createState() => _AddTodoSheetState();
}

class _AddTodoSheetState extends State<_AddTodoSheet> {
  final _controller = TextEditingController();
  TodoPriority _priority = TodoPriority.orta;
  String _category = 'Genel';
  DateTime? _dueDate;

  @override
  void dispose() {
    _controller.dispose();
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
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: isDark ? AppColors.agBorder : AppColors.paperGrid,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Yeni Görev',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : AppColors.textDark,
            ),
          ),
          const SizedBox(height: 16),
          // Metin alanı
          TextField(
            controller: _controller,
            autofocus: true,
            maxLines: 3,
            minLines: 1,
            style: TextStyle(
              color: isDark ? Colors.white.withValues(alpha: 0.87) : AppColors.textDark,
            ),
            decoration: InputDecoration(
              hintText: 'Görev açıklaması...',
              hintStyle: TextStyle(
                color: isDark ? Colors.white38 : AppColors.textLight,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: isDark ? AppColors.agBorder : AppColors.paperGrid,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: isDark ? AppColors.agBorder : AppColors.paperGrid,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.agAccent, width: 2),
              ),
              filled: true,
              fillColor: isDark ? AppColors.agCard : AppColors.paperCream,
            ),
          ),
          const SizedBox(height: 12),
          // Öncelik
          Row(
            children: [
              Text('Öncelik:',
                  style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.white70 : AppColors.textMedium)),
              const SizedBox(width: 12),
              ...TodoPriority.values.map((p) {
                final (label, color) = switch (p) {
                  TodoPriority.yuksek => ('Yüksek', AppColors.priorityHigh),
                  TodoPriority.orta   => ('Orta',   AppColors.priorityMedium),
                  TodoPriority.dusuk  => ('Düşük',  AppColors.priorityLow),
                };
                final selected = _priority == p;
                return GestureDetector(
                  onTap: () => setState(() => _priority = p),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: AppConstants.animFast),
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: selected
                          ? color.withValues(alpha: 0.2)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: selected ? color : (isDark ? AppColors.agBorder : AppColors.paperGrid),
                        width: selected ? 1.5 : 1,
                      ),
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 12,
                        color: selected ? color : (isDark ? Colors.white54 : AppColors.textMedium),
                        fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
          const SizedBox(height: 12),
          // Kategori dropdown
          Row(
            children: [
              Text('Kategori:',
                  style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.white70 : AppColors.textMedium)),
              const SizedBox(width: 12),
              DropdownButton<String>(
                value: _category,
                underline: const SizedBox(),
                dropdownColor: isDark ? AppColors.agSurface : Colors.white,
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? Colors.white.withValues(alpha: 0.87) : AppColors.textDark,
                ),
                items: AppConstants.todoCategories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _category = v);
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Ekle butonu
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              icon: const Icon(Icons.add_task),
              label: const Text('Görev Ekle'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.agAccent,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                if (_controller.text.trim().isEmpty) return;
                final item = TodoItem(
                  id: _uuid.v4(),
                  pageId: 'standalone',
                  x: 0, y: 0,
                  text: _controller.text.trim(),
                  priority: _priority,
                  category: _category,
                  dueDate: _dueDate,
                  isStandalone: true,
                );
                widget.onAdd(item);
                Navigator.pop(context);
              },
            ),
          ),
        ],
      ),
    );
  }
}
