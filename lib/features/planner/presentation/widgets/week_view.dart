/// Hafta görünümü — Fiziksel ajanda/defter tasarımı.
/// Açık defter gibi iki sayfaya yayılmış hissi verir.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planner_app/core/utils/date_utils.dart';
import 'package:planner_app/features/planner/domain/entities/planner_entities.dart';
import 'package:planner_app/features/planner/presentation/controllers/planner_providers.dart';
import 'package:planner_app/features/editor/presentation/pages/editor_page.dart';

class WeekView extends ConsumerWidget {
  const WeekView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDate = ref.watch(selectedDateProvider);
    final weekDays = DateUtils2.weekDays(selectedDate);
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
          // ─── Header: Defter Üst Kısmı ───
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: theme.colorScheme.primary, width: 2)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: () => ref.read(selectedDateProvider.notifier).state = selectedDate.subtract(const Duration(days: 7)),
                  icon: const Icon(Icons.arrow_back_ios, size: 18),
                ),
                Column(
                  children: [
                    Text(
                      'HAFTALIK PLAN',
                      style: TextStyle(
                        fontSize: 12,
                        letterSpacing: 2,
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${DateUtils2.toShort(weekDays.first)} — ${DateUtils2.toShort(weekDays.last)}',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () => ref.read(selectedDateProvider.notifier).state = selectedDate.add(const Duration(days: 7)),
                  icon: const Icon(Icons.arrow_forward_ios, size: 18),
                ),
              ],
            ),
          ),

          // ─── Haftalık Grid (Kağıt Bölmeleri) ───
          Expanded(
            child: pages.when(
              data: (allPages) => LayoutBuilder(
                builder: (context, constraints) {
                  // Ekrana göre kolon sayısı (Defterin iki sayfası gibi)
                  final isWide = constraints.maxWidth > 600;
                  return GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: isWide ? 4 : 2, // 7 gün + 1 notlar bölümü = 8 kutu
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: isWide ? 0.8 : 0.6,
                    ),
                    itemCount: 8, // 7 gün + 1 ekstra (Notes)
                    itemBuilder: (context, index) {
                      if (index == 7) {
                        return _buildNotesBox(theme);
                      }
                      
                      final day = weekDays[index];
                      final isToday = DateUtils2.isSameDay(day, DateUtils2.today());
                      final hasPage = allPages.any((p) => p.dateKey == DateUtils2.toKey(day));
                      
                      return _DayCard(
                        date: day,
                        isToday: isToday,
                        hasPage: hasPage,
                        onTap: () {
                          ref.read(selectedDateProvider.notifier).state = day;
                          _openEditor(context, ref, day);
                        },
                      );
                    },
                  );
                }
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => const Center(child: Text('Hata oluştu')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotesBox(ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.05),
        border: Border.all(color: theme.dividerColor),
        borderRadius: BorderRadius.circular(4),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'NOTLAR',
            style: TextStyle(
              fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 8),
          // Çizgili not alanı efekti
          Expanded(
            child: ListView.builder(
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 10,
              itemBuilder: (context, i) => Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: theme.dividerColor, width: 1)),
                ),
              ),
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
      paperType: PaperType.weeklyPlan,
    );
    if (context.mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => EditorPage(page: page)),
      );
    }
  }
}

class _DayCard extends StatelessWidget {
  final DateTime date;
  final bool isToday;
  final bool hasPage;
  final VoidCallback onTap;

  const _DayCard({required this.date, required this.isToday, required this.hasPage, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dayNames = ['PAZARTESİ', 'SALI', 'ÇARŞAMBA', 'PERŞEMBE', 'CUMA', 'CUMARTESİ', 'PAZAR'];
    final isWeekend = date.weekday == 6 || date.weekday == 7;

    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: isToday ? theme.colorScheme.primary : theme.dividerColor, width: isToday ? 2 : 1),
          borderRadius: BorderRadius.circular(4),
          color: isWeekend ? theme.colorScheme.onSurface.withValues(alpha: 0.02) : Colors.transparent,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Kutu başlığı (Gün adı ve rakam)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: isToday ? theme.colorScheme.primary : theme.dividerColor)),
                color: isToday ? theme.colorScheme.primary.withValues(alpha: 0.1) : Colors.transparent,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    dayNames[date.weekday - 1],
                    style: TextStyle(
                      fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5,
                      color: isToday ? theme.colorScheme.primary : theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                  Text(
                    '${date.day}',
                    style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold,
                      color: isToday ? theme.colorScheme.primary : theme.colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
            // Kutu içi (Ajanda çizgileri)
            Expanded(
              child: Stack(
                children: [
                  ListView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(top: 8),
                    itemCount: 10,
                    itemBuilder: (context, i) => Container(
                      margin: const EdgeInsets.only(bottom: 16, left: 8, right: 8),
                      decoration: BoxDecoration(
                        border: Border(bottom: BorderSide(color: theme.dividerColor.withValues(alpha: 0.5), width: 1)),
                      ),
                    ),
                  ),
                  if (hasPage)
                    Center(
                      child: Icon(Icons.edit_document, size: 32, color: Colors.grey.withValues(alpha: 0.3)),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
