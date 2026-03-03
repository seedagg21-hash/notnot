/// Responsive ana kabuk — Defterhane, Ajanda, Notlar, Görevler, Ayarlar
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planner_app/core/constants/app_constants.dart';
import 'package:planner_app/core/theme/app_theme.dart';
import 'package:planner_app/features/planner/presentation/controllers/planner_providers.dart';
import 'package:planner_app/features/planner/presentation/pages/planner_page_view.dart';
import 'package:planner_app/features/notes/presentation/pages/notes_page.dart';
import 'package:planner_app/features/todo/presentation/pages/todo_page.dart';
import 'package:planner_app/features/library/presentation/pages/notebooks_home_page.dart';
import 'package:planner_app/features/settings/presentation/pages/settings_page.dart';

class MainShell extends ConsumerWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedTab = ref.watch(selectedTabProvider);
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth >= AppConstants.tabletBreakpoint;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final screens = [
      const NotebooksHomePage(),  // Defterhane (ana sayfa)
      const PlannerPageView(),    // Ajanda
      const NotesPage(),          // Notlar
      const TodoPage(),            // Görevler
      const SettingsPage(),       // Ayarlar
    ];

    const navItems = [
      NavigationDestination(
        icon: Icon(Icons.book_outlined),
        selectedIcon: Icon(Icons.book),
        label: 'Defterler',
      ),
      NavigationDestination(
        icon: Icon(Icons.calendar_today_outlined),
        selectedIcon: Icon(Icons.calendar_today),
        label: 'Ajanda',
      ),
      NavigationDestination(
        icon: Icon(Icons.note_alt_outlined),
        selectedIcon: Icon(Icons.note_alt),
        label: 'Notlar',
      ),
      NavigationDestination(
        icon: Icon(Icons.check_box_outlined),
        selectedIcon: Icon(Icons.check_box),
        label: 'Görevler',
      ),
      NavigationDestination(
        icon: Icon(Icons.settings_outlined),
        selectedIcon: Icon(Icons.settings),
        label: 'Ayarlar',
      ),
    ];

    final railDestinations = const [
      NavigationRailDestination(
        icon: Icon(Icons.book_outlined),
        selectedIcon: Icon(Icons.book),
        label: Text('Defterler'),
      ),
      NavigationRailDestination(
        icon: Icon(Icons.calendar_today_outlined),
        selectedIcon: Icon(Icons.calendar_today),
        label: Text('Ajanda'),
      ),
      NavigationRailDestination(
        icon: Icon(Icons.note_alt_outlined),
        selectedIcon: Icon(Icons.note_alt),
        label: Text('Notlar'),
      ),
      NavigationRailDestination(
        icon: Icon(Icons.check_box_outlined),
        selectedIcon: Icon(Icons.check_box),
        label: Text('Görevler'),
      ),
      NavigationRailDestination(
        icon: Icon(Icons.settings_outlined),
        selectedIcon: Icon(Icons.settings),
        label: Text('Ayarlar'),
      ),
    ];

    if (isTablet) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: selectedTab,
              onDestinationSelected: (i) {
                ref.read(selectedTabProvider.notifier).state = i;
              },
              labelType: NavigationRailLabelType.all,
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [AppColors.agAccent, AppColors.agAccentLight],
                        ),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.agAccent.withValues(alpha: 0.4),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.auto_stories, size: 22, color: Colors.white),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Paper',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: isDark ? AppColors.agAccentLight : AppColors.accentPrimary,
                        fontSize: 11,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              destinations: railDestinations,
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: AppConstants.animNormal),
                child: KeyedSubtree(
                  key: ValueKey(selectedTab),
                  child: screens[selectedTab],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: AppConstants.animNormal),
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: child,
        ),
        child: KeyedSubtree(
          key: ValueKey(selectedTab),
          child: screens[selectedTab],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedTab,
        onDestinationSelected: (i) {
          ref.read(selectedTabProvider.notifier).state = i;
        },
        destinations: navItems,
        height: 65,
        animationDuration: const Duration(milliseconds: AppConstants.animNormal),
      ),
    );
  }
}
