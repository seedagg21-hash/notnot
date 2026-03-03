/// Ajanda ana ekranı.
/// Gün/Hafta/Ay görünümü seçimi + takvim navigasyonu.
/// Seçilen tarihin sayfasını otomatik oluşturup editöre yönlendirir.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planner_app/core/utils/date_utils.dart';
import 'package:planner_app/features/planner/domain/entities/planner_entities.dart';
import 'package:planner_app/features/planner/presentation/controllers/planner_providers.dart';
import 'package:planner_app/features/planner/presentation/widgets/day_view.dart';
import 'package:planner_app/features/planner/presentation/widgets/week_view.dart';
import 'package:planner_app/features/planner/presentation/widgets/month_view.dart';
import 'package:planner_app/features/editor/presentation/pages/editor_page.dart';

/// Ajanda ekranı — gün/hafta/ay görünümü ile
class PlannerPageView extends ConsumerWidget {
  const PlannerPageView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDate = ref.watch(selectedDateProvider);
    final viewType = ref.watch(plannerViewTypeProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          DateUtils2.toMonthYear(selectedDate),
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
        ),
        actions: [
          // "Bugün" butonu
          TextButton.icon(
            onPressed: () {
              ref.read(selectedDateProvider.notifier).state = DateUtils2.today();
            },
            icon: const Icon(Icons.today, size: 18),
            label: const Text('Bugün'),
          ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: _ViewTypeTabs(viewType: viewType, ref: ref),
        ),
      ),
      body: _buildView(viewType),
      // FAB: Seçili günün sayfasını aç / düzenle
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(context, ref, selectedDate, viewType),
        icon: const Icon(Icons.edit),
        label: const Text('Düzenle'),
      ),
    );
  }

  Widget _buildView(ViewType viewType) {
    switch (viewType) {
      case ViewType.daily:
        return const DayView();
      case ViewType.weekly:
        return const WeekView();
      case ViewType.monthly:
        return const MonthView();
    }
  }

  /// Editör sayfasını aç — sayfa yoksa otomatik oluştur
  void _openEditor(
    BuildContext context,
    WidgetRef ref,
    DateTime date,
    ViewType viewType,
  ) async {
    final pagesNotifier = ref.read(allPagesProvider.notifier);
    final dateKey = DateUtils2.toKey(date);
    final page = await pagesNotifier.getOrCreatePage(dateKey, viewType);

    if (context.mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => EditorPage(page: page),
        ),
      );
    }
  }
}

/// Görünüm tipi sekmeleri
class _ViewTypeTabs extends StatelessWidget {
  final ViewType viewType;
  final WidgetRef ref;

  const _ViewTypeTabs({required this.viewType, required this.ref});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: ViewType.values.map((type) {
          final isSelected = type == viewType;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: ChoiceChip(
                label: Text(_label(type)),
                selected: isSelected,
                onSelected: (_) {
                  ref.read(plannerViewTypeProvider.notifier).state = type;
                },
                selectedColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
                labelStyle: TextStyle(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  String _label(ViewType type) {
    switch (type) {
      case ViewType.daily:
        return 'Gün';
      case ViewType.weekly:
        return 'Hafta';
      case ViewType.monthly:
        return 'Ay';
    }
  }
}
