/// Ana uygulama widget'ı — Onboarding + MaterialApp + Tema.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/main_shell.dart';
import 'package:planner_app/features/planner/presentation/controllers/planner_providers.dart';
import 'package:planner_app/features/planner/presentation/controllers/notebook_providers.dart';
import 'package:planner_app/features/library/presentation/pages/onboarding_page.dart';

class PlannerApp extends ConsumerWidget {
  const PlannerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final hasSeenOnboarding = ref.watch(hasSeenOnboardingProvider);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Paper — Ajanda & Not Defteri',
      themeMode: themeMode,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      home: hasSeenOnboarding ? const MainShell() : const OnboardingPage(),
    );
  }
}
