/// Ayarlar sayfası — Sayfa arka plan teması seçici dahil premium tasarım.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planner_app/core/theme/app_theme.dart';
import 'package:planner_app/features/planner/domain/entities/planner_entities.dart';
import 'package:planner_app/features/planner/presentation/controllers/planner_providers.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode     = ref.watch(themeModeProvider);
    final defaultTemplate = ref.watch(defaultTemplateProvider);
    final defaultPaper  = ref.watch(defaultPaperProvider);
    final penSize       = ref.watch(penSizeProvider);
    final smoothing     = ref.watch(smoothingLevelProvider);
    final pageTheme     = ref.watch(pageThemeProvider);
    final isDark        = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('⚙️ Ayarlar')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ─── Görünüm ───
          _SectionTitle('Görünüm'),
          _PremiumCard(
            isDark: isDark,
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.brightness_6, color: AppColors.agAccent),
                  title: const Text('Uygulama Teması'),
                  subtitle: Text(_themeName(themeMode)),
                  trailing: DropdownButton<ThemeMode>(
                    value: themeMode,
                    underline: const SizedBox(),
                    dropdownColor: isDark ? AppColors.agSurface : Colors.white,
                    items: const [
                      DropdownMenuItem(
                          value: ThemeMode.system, child: Text('Sistem')),
                      DropdownMenuItem(
                          value: ThemeMode.light, child: Text('Açık')),
                      DropdownMenuItem(
                          value: ThemeMode.dark, child: Text('Koyu')),
                    ],
                    onChanged: (m) {
                      if (m != null) {
                        ref.read(themeModeProvider.notifier).setMode(m);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // ─── Sayfa Arka Plan Teması ───
          _SectionTitle('Kağıt / Sayfa Teması'),
          _PageThemeSelector(
              currentTheme: pageTheme, isDark: isDark, ref: ref),

          const SizedBox(height: 16),

          // ─── Ajanda ───
          _SectionTitle('Ajanda'),
          _PremiumCard(
            isDark: isDark,
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.view_day, color: AppColors.agAccent),
                  title: const Text('Varsayılan Görünüm'),
                  trailing: DropdownButton<ViewType>(
                    value: defaultTemplate,
                    underline: const SizedBox(),
                    dropdownColor: isDark ? AppColors.agSurface : Colors.white,
                    items: const [
                      DropdownMenuItem(
                          value: ViewType.daily, child: Text('Günlük')),
                      DropdownMenuItem(
                          value: ViewType.weekly, child: Text('Haftalık')),
                      DropdownMenuItem(
                          value: ViewType.monthly, child: Text('Aylık')),
                    ],
                    onChanged: (t) {
                      if (t != null) {
                        ref
                            .read(defaultTemplateProvider.notifier)
                            .setTemplate(t);
                      }
                    },
                  ),
                ),
                Divider(
                    height: 1,
                    color: isDark ? AppColors.agBorder : AppColors.paperGrid),
                ListTile(
                  leading: Icon(Icons.grid_on, color: AppColors.agAccent),
                  title: const Text('Varsayılan Kağıt Tipi'),
                  trailing: DropdownButton<PaperType>(
                    value: defaultPaper,
                    underline: const SizedBox(),
                    dropdownColor: isDark ? AppColors.agSurface : Colors.white,
                    items: const [
                      DropdownMenuItem(
                          value: PaperType.blank, child: Text('Boş')),
                      DropdownMenuItem(
                          value: PaperType.lined, child: Text('Çizgili')),
                      DropdownMenuItem(
                          value: PaperType.dotGrid, child: Text('Noktalı')),
                      DropdownMenuItem(
                          value: PaperType.squareGrid, child: Text('Kareli')),
                      DropdownMenuItem(
                          value: PaperType.cornell, child: Text('Cornell')),
                      DropdownMenuItem(
                          value: PaperType.todoList, child: Text('To-Do')),
                      DropdownMenuItem(
                          value: PaperType.meetingNotes,
                          child: Text('Toplantı')),
                    ],
                    onChanged: (p) {
                      if (p != null) {
                        ref.read(defaultPaperProvider.notifier).setPaper(p);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // ─── Kalem Ayarları ───
          _SectionTitle('Kalem Ayarları'),
          _PremiumCard(
            isDark: isDark,
            child: Column(
              children: [
                ListTile(
                  leading:
                      Icon(Icons.line_weight, color: AppColors.agAccent),
                  title: const Text('Kalem Kalınlığı'),
                  subtitle:
                      Text('${penSize.toStringAsFixed(1)} px'),
                ),
                Slider(
                  value: penSize,
                  min: 1,
                  max: 20,
                  divisions: 19,
                  activeColor: AppColors.agAccent,
                  onChanged: (v) =>
                      ref.read(penSizeProvider.notifier).state = v,
                ),
                Divider(
                    height: 1,
                    color: isDark ? AppColors.agBorder : AppColors.paperGrid),
                ListTile(
                  leading: Icon(Icons.blur_on, color: AppColors.agAccent),
                  title: const Text('Smoothing'),
                  subtitle: Text('$smoothing'),
                ),
                Slider(
                  value: smoothing.toDouble(),
                  min: 1,
                  max: 5,
                  divisions: 4,
                  activeColor: AppColors.agAccent,
                  onChanged: (v) =>
                      ref.read(smoothingLevelProvider.notifier).state =
                          v.toInt(),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // ─── Veri Yönetimi ───
          _SectionTitle('Veri Yönetimi'),
          _PremiumCard(
            isDark: isDark,
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.backup, color: AppColors.agAccent),
                  title: const Text('Verileri Yedekle'),
                  subtitle: const Text('JSON olarak indir'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _backup(context, ref),
                ),
                Divider(
                    height: 1,
                    color: isDark ? AppColors.agBorder : AppColors.paperGrid),
                ListTile(
                  leading: Icon(Icons.restore, color: AppColors.agAccent),
                  title: const Text('Yedeği Geri Yükle'),
                  subtitle: const Text('JSON dosyasından içe aktar'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _restore(context, ref),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // ─── Hakkında ───
          _SectionTitle('Hakkında'),
          _PremiumCard(
            isDark: isDark,
            child: ListTile(
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.agAccent, AppColors.agAccentLight],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.auto_stories,
                    color: Colors.white, size: 20),
              ),
              title: const Text(
                'notnot',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: const Text('v3.0.0 — Antigravity Edition'),
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  String _themeName(ThemeMode m) {
    switch (m) {
      case ThemeMode.system:
        return 'Sistem';
      case ThemeMode.light:
        return 'Açık';
      case ThemeMode.dark:
        return 'Koyu';
    }
  }

  Future<void> _backup(BuildContext context, WidgetRef ref) async {
    try {
      final repo = ref.read(pageRepositoryProvider);
      final jsonData = await repo.exportAllAsJson();
      if (context.mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('✅ Yedek Hazır'),
            content: SizedBox(
              width: 400,
              height: 300,
              child: SingleChildScrollView(
                child: SelectableText(jsonData,
                    style: const TextStyle(fontSize: 11)),
              ),
            ),
            actions: [
              FilledButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Tamam'),
              )
            ],
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Hata: $e')));
      }
    }
  }

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Yedeği Geri Yükle'),
        content: SizedBox(
          width: 400,
          height: 300,
          child: TextField(
            controller: controller,
            maxLines: null,
            decoration: const InputDecoration(
              hintText: 'JSON verisini buraya yapıştırın...',
              border: OutlineInputBorder(),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('İptal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Geri Yükle'),
          ),
        ],
      ),
    );
    if (confirm == true && controller.text.isNotEmpty) {
      try {
        final repo = ref.read(pageRepositoryProvider);
        await repo.importFromJson(controller.text);
        ref.read(allPagesProvider.notifier).loadAll();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('✅ Veriler geri yüklendi!')));
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('Hata: $e')));
        }
      }
    }
    controller.dispose();
  }
}

// ─── Sayfa Tema Seçici ──────────────────────────────────

class _PageThemeSelector extends StatelessWidget {
  final PageTheme currentTheme;
  final bool isDark;
  final WidgetRef ref;

  const _PageThemeSelector({
    required this.currentTheme,
    required this.isDark,
    required this.ref,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 0),
        itemCount: PageTheme.values.length,
        itemBuilder: (ctx, i) {
          final theme = PageTheme.values[i];
          final selected = theme == currentTheme;
          return GestureDetector(
            onTap: () =>
                ref.read(pageThemeProvider.notifier).setTheme(theme),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 12),
              width: 80,
              decoration: BoxDecoration(
                color: theme.backgroundColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: selected ? AppColors.agAccent : Colors.transparent,
                  width: selected ? 2.5 : 0,
                ),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: AppColors.agAccent.withValues(alpha: 0.3),
                          blurRadius: 8,
                          spreadRadius: 1,
                        )
                      ]
                    : [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        )
                      ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Çizgi önizleme
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      children: List.generate(
                        3,
                        (j) => Container(
                          height: 2,
                          margin: const EdgeInsets.symmetric(vertical: 3),
                          decoration: BoxDecoration(
                            color: theme.lineColor,
                            borderRadius: BorderRadius.circular(1),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (selected)
                    const Icon(Icons.check_circle,
                        size: 16, color: AppColors.agAccent),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─── Yardımcı Widget'lar ────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8, left: 4),
        child: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 13,
            color: Theme.of(context).colorScheme.primary,
            letterSpacing: 0.5,
          ),
        ),
      );
}

class _PremiumCard extends StatelessWidget {
  final Widget child;
  final bool isDark;
  const _PremiumCard({required this.child, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.agCard : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.agBorder : AppColors.paperGrid,
          width: 1,
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: child,
      ),
    );
  }
}
