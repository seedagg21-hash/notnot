/// Ay görünümü — Fiziksel ajanda/defter takvimi tasarımı.
/// Minimalist ve keskin typography.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planner_app/core/utils/date_utils.dart';
import 'package:planner_app/features/planner/domain/entities/planner_entities.dart';
import 'package:planner_app/features/planner/presentation/controllers/planner_providers.dart';
import 'package:planner_app/features/editor/presentation/pages/editor_page.dart';

class MonthView extends ConsumerWidget {
  const MonthView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDate = ref.watch(selectedDateProvider);
    final calendarDays = DateUtils2.calendarDays(selectedDate);
    final pages = ref.watch(allPagesProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(8),
        boxShadow: isDark ? [] : [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10, offset: const Offset(4, 4),
          )
        ],
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        children: [
          // ─── Header: Ay Başlığı ───
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: () {
                    final prev = DateTime(selectedDate.year, selectedDate.month - 1, 1);
                    ref.read(selectedDateProvider.notifier).state = prev;
                  },
                  icon: const Icon(Icons.arrow_back_ios, size: 18),
                ),
                Text(
                  DateUtils2.toMonthYear(selectedDate).toUpperCase(),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 4,
                    color: theme.colorScheme.primary,
                  ),
                ),
                IconButton(
                  onPressed: () {
                    final next = DateTime(selectedDate.year, selectedDate.month + 1, 1);
                    ref.read(selectedDateProvider.notifier).state = next;
                  },
                  icon: const Icon(Icons.arrow_forward_ios, size: 18),
                ),
              ],
            ),
          ),

          // ─── Takvim Grid Başlıkları ───
          Container(
            decoration: BoxDecoration(
              border: Border.symmetric(horizontal: BorderSide(color: theme.colorScheme.primary, width: 2)),
              color: theme.colorScheme.primary.withValues(alpha: 0.05),
            ),
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: ['PZT', 'SAL', 'ÇAR', 'PER', 'CUM', 'CMT', 'PAZ'].map((d) {
                return Expanded(
                  child: Center(
                    child: Text(
                      d,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          // ─── Takvim Grid (Kutular) ───
          Expanded(
            child: pages.when(
              data: (allPages) => GridView.builder(
                padding: EdgeInsets.zero,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  crossAxisSpacing: 0,
                  mainAxisSpacing: 0,
                  childAspectRatio: 0.85,
                ),
                itemCount: calendarDays.length,
                itemBuilder: (context, index) {
                  final day = calendarDays[index];
                  final isCurrentMonth = day.month == selectedDate.month;
                  final isToday = DateUtils2.isSameDay(day, DateUtils2.today());
                  final hasPage = allPages.any((p) => p.dateKey == DateUtils2.toKey(day));

                  return InkWell(
                    onTap: () {
                      ref.read(selectedDateProvider.notifier).state = day;
                      ref.read(plannerViewTypeProvider.notifier).state = ViewType.daily;
                      _openEditor(context, ref, day);
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border(
                          right: BorderSide(color: theme.dividerColor.withValues(alpha: 0.6)),
                          bottom: BorderSide(color: theme.dividerColor.withValues(alpha: 0.6)),
                        ),
                        color: isToday 
                            ? theme.colorScheme.primary.withValues(alpha: 0.1) 
                            : !isCurrentMonth 
                                ? theme.colorScheme.onSurface.withValues(alpha: 0.02) 
                                : Colors.transparent,
                      ),
                      padding: const EdgeInsets.all(4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start, // Sola dayalı Moleskine tarzı
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${day.day}',
                                style: TextStyle(
                                  fontWeight: isToday ? FontWeight.bold : FontWeight.w500,
                                  color: !isCurrentMonth
                                      ? theme.colorScheme.onSurface.withValues(alpha: 0.3)
                                      : isToday
                                          ? theme.colorScheme.primary
                                          : theme.colorScheme.onSurface,
                                  fontSize: 14,
                                ),
                              ),
                              if (hasPage)
                                Icon(Icons.edit_document, size: 10, color: theme.colorScheme.primary.withValues(alpha: 0.7)),
                            ],
                          ),
                          // Minik çizgiler
                          Expanded(
                            child: ListView.builder(
                              physics: const NeverScrollableScrollPhysics(),
                              padding: const EdgeInsets.only(top: 4),
                              itemCount: 4,
                              itemBuilder: (c, i) => Container(
                                margin: const EdgeInsets.only(bottom: 6),
                                height: 1,
                                color: theme.dividerColor.withValues(alpha: 0.4),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => const Center(child: Text('Hata oluştu')),
            ),
          ),
        ],
      ),
    );
  }

  void _openEditor(BuildContext context, WidgetRef ref, DateTime date) async {
    final notifier = ref.read(allPagesProvider.notifier);
    final page = await notifier.getOrCreatePage(
      DateUtils2.toKey(date),
      ViewType.daily,
      paperType: PaperType.blank,
    );
    if (context.mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => EditorPage(page: page)),
      );
    }
  }
}
