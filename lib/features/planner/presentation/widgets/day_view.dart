/// Gün görünümü — Fiziksel ajanda/defter tasarımı.
/// Sol tarafta cilt payı (binder rings), sağda saatli planlayıcı.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planner_app/core/theme/app_theme.dart';
import 'package:planner_app/core/utils/date_utils.dart';
import 'package:planner_app/features/planner/domain/entities/planner_entities.dart';
import 'package:planner_app/features/planner/presentation/controllers/planner_providers.dart';
import 'package:planner_app/features/editor/presentation/pages/editor_page.dart';

class DayView extends ConsumerWidget {
  const DayView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDate = ref.watch(selectedDateProvider);
    final pages = ref.watch(allPagesProvider);
    final dateKey = DateUtils2.toKey(selectedDate);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(16),
          bottomRight: Radius.circular(16),
          topLeft: Radius.circular(4),
          bottomLeft: Radius.circular(4),
        ),
        boxShadow: isDark ? [] : [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10, offset: const Offset(4, 4),
          )
        ],
        border: Border.all(color: theme.dividerColor),
      ),
      child: Stack(
        children: [
          // ─── Sayfa İçeriği ───
          Padding(
            padding: const EdgeInsets.only(left: 32), // Cilt payı için boşluk
            child: Column(
              children: [
                // Başlık Alanı
                _buildHeader(context, ref, selectedDate, pages, dateKey, theme),
                
                // Ayraç Çizgisi
                Divider(color: theme.colorScheme.primary.withValues(alpha: 0.3), thickness: 2, height: 1),
                
                // Saat Çizelgesi (Defter çizgileri gibi)
                Expanded(child: _buildTimeline(context, ref, selectedDate, theme)),
              ],
            ),
          ),
          
          // ─── Cilt Payı ve Delikler (Binder Rings) ───
          Positioned(
            left: 0, top: 0, bottom: 0,
            width: 24,
            child: Container(
              decoration: BoxDecoration(
                border: Border(right: BorderSide(color: theme.dividerColor)),
                gradient: LinearGradient(
                  colors: [
                    theme.dividerColor.withValues(alpha: 0.3),
                    Colors.transparent,
                  ],
                  begin: Alignment.centerLeft, end: Alignment.centerRight,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(12, (index) => _buildBinderHole(isDark)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBinderHole(bool isDark) {
    return Container(
      width: 12, height: 12,
      decoration: BoxDecoration(
        color: isDark ? AppColors.agBackground : Colors.grey[300],
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 2, offset: const Offset(1, 1),
          )
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, WidgetRef ref, DateTime selectedDate, AsyncValue<List<PlannerPage>> pages, String dateKey, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateUtils2.toDisplay(selectedDate).toUpperCase(),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 8),
                pages.when(
                  data: (list) {
                    final hasPage = list.any((p) => p.dateKey == dateKey && p.viewType == ViewType.daily);
                    return Row(
                      children: [
                        Icon(hasPage ? Icons.edit_document : Icons.note_add, 
                             size: 16, color: theme.colorScheme.onSurface.withValues(alpha: 0.5)),
                        const SizedBox(width: 8),
                        Text(
                          hasPage ? 'Notlar eklendi — Dokunup düzenleyin' : 'Bu güne ait not yok — Üzerine tıklayın',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontStyle: FontStyle.italic,
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                          ),
                        ),
                      ],
                    );
                  },
                  loading: () => const Text('Yükleniyor...'),
                  error: (_, __) => const Text('Hata'),
                ),
              ],
            ),
          ),
          // Mini Navigator
          Row(
            children: [
              IconButton(
                onPressed: () => ref.read(selectedDateProvider.notifier).state = selectedDate.subtract(const Duration(days: 1)),
                icon: const Icon(Icons.arrow_back_ios, size: 16),
              ),
              InkWell(
                onTap: () => _pickDate(context, ref, selectedDate),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    DateUtils2.toShort(selectedDate),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              IconButton(
                onPressed: () => ref.read(selectedDateProvider.notifier).state = selectedDate.add(const Duration(days: 1)),
                icon: const Icon(Icons.arrow_forward_ios, size: 16),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildTimeline(BuildContext context, WidgetRef ref, DateTime selectedDate, ThemeData theme) {
    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 24),
      itemCount: 24,
      itemBuilder: (context, hour) {
        return InkWell(
          onTap: () => _openEditor(context, ref, selectedDate),
          child: Container(
            height: 60,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                SizedBox(
                  width: 50,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '${hour.toString().padLeft(2, '0')}:00',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.primary.withValues(alpha: 0.6),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: theme.dividerColor,
                          width: 1, // Kalemle çizilmiş gibi ince çizgi
                        ),
                      ),
                    ),
                    child: (hour >= 9 && hour <= 18) 
                      ? Align(
                          alignment: Alignment.bottomLeft,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 6, left: 8),
                            child: Container(
                              width: 3, height: 3,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary.withValues(alpha: 0.3),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        )
                      : null,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _pickDate(BuildContext context, WidgetRef ref, DateTime current) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      locale: const Locale('tr', 'TR'),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(
            primary: AppColors.accentPrimary,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      ref.read(selectedDateProvider.notifier).state = picked;
    }
  }

  void _openEditor(BuildContext context, WidgetRef ref, DateTime date) async {
    final notifier = ref.read(allPagesProvider.notifier);
    final page = await notifier.getOrCreatePage(
      DateUtils2.toKey(date),
      ViewType.daily,
      paperType: PaperType.lined,
    );
    if (context.mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => EditorPage(page: page)),
      );
    }
  }
}
