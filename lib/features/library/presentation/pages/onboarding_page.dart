/// Onboarding & Defter Seçimi Ekranı — Paper tarzı kitap seçme animasyonu.
/// İlk açılışta gösterilir, kullanıcı defter tipi seçer.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planner_app/core/theme/app_theme.dart';
import 'package:planner_app/features/planner/domain/entities/notebook_entities.dart';
import 'package:planner_app/features/planner/presentation/controllers/notebook_providers.dart';
import 'package:planner_app/core/widgets/main_shell.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  int _step = 0; // 0: karşılama, 1: defter tipi seç, 2: isim ver, 3: hazır
  NotebookType? _selectedType;
  final _nameController = TextEditingController(text: 'İlk Defterim');
  int _selectedColor = 0;
  bool _isCreating = false;

  static const _notebookColors = [
    Color(0xFF7C3AED), // Antigravity mor
    Color(0xFF0EA5E9), // Mavi
    Color(0xFF10B981), // Yeşil
    Color(0xFFEF4444), // Kırmızı
    Color(0xFFF59E0B), // Sarı
    Color(0xFFEC4899), // Pembe
    Color(0xFF6366F1), // İndigo
    Color(0xFF14B8A6), // Teal
    Color(0xFFD4AF37), // Altın
    Color(0xFF8B5CF6), // Violet
    Color(0xFFFF6B6B), // Coral
    Color(0xFF4CAF50), // Yeşil 2
  ];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(duration: const Duration(milliseconds: 600), vsync: this);
    _slideController = AnimationController(duration: const Duration(milliseconds: 500), vsync: this);
    _fadeAnim = CurvedAnimation(parent: _fadeController, curve: Curves.easeIn);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero)
        .animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic));
    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _nextStep() async {
    if (_step == 2) {
      // Defter oluştur
      if (_selectedType == null) return;
      setState(() => _isCreating = true);

      await ref.read(notebooksProvider.notifier).addNotebook(
        title: _nameController.text.trim().isEmpty
            ? 'İlk Defterim'
            : _nameController.text.trim(),
        type: _selectedType!,
        coverColorIndex: _selectedColor,
      );

      await ref.read(hasSeenOnboardingProvider.notifier).markSeen();

      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => const MainShell(),
            transitionsBuilder: (_, anim, __, child) =>
                FadeTransition(opacity: anim, child: child),
            transitionDuration: const Duration(milliseconds: 500),
          ),
        );
      }
      return;
    }

    _fadeController.reset();
    _slideController.reset();
    setState(() => _step++);
    _fadeController.forward();
    _slideController.forward();
  }

  void _prevStep() {
    if (_step == 0) return;
    _fadeController.reset();
    _slideController.reset();
    setState(() => _step--);
    _fadeController.forward();
    _slideController.forward();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: isDark ? AppColors.agBackground : AppColors.paperCream,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: SlideTransition(
            position: _slideAnim,
            child: Column(
              children: [
                // Progress bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                  child: Row(
                    children: List.generate(3, (i) {
                      final active = i <= _step;
                      return Expanded(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          height: 3,
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          decoration: BoxDecoration(
                            color: active
                                ? AppColors.agAccent
                                : (isDark ? AppColors.agBorder : AppColors.paperGrid),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: _buildStep(isDark, size),
                  ),
                ),
                // Alt butonlar
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                  child: _buildButtons(isDark),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStep(bool isDark, Size size) {
    switch (_step) {
      case 0:
        return _buildWelcomeStep(isDark);
      case 1:
        return _buildTypeStep(isDark);
      case 2:
        return _buildNameStep(isDark);
      default:
        return _buildWelcomeStep(isDark);
    }
  }

  Widget _buildWelcomeStep(bool isDark) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Logo
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.agAccent, AppColors.agAccentLight],
            ),
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: AppColors.agAccent.withValues(alpha: 0.4),
                blurRadius: 24,
                spreadRadius: 4,
              ),
            ],
          ),
          child: const Icon(Icons.auto_stories, size: 48, color: Colors.white),
        ),
        const SizedBox(height: 32),
        Text(
          'Paper',
          style: TextStyle(
            fontSize: 42,
            fontWeight: FontWeight.w800,
            color: isDark ? Colors.white : AppColors.textDark,
            letterSpacing: -1,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Dijital Ajanda & Not Defteri',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: isDark ? Colors.white54 : AppColors.textMedium,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 48),
        // Özellik listesi
        _FeatureRow(
          icon: Icons.note_alt_outlined,
          title: 'Not Defteri',
          subtitle: 'Ders notu, günlük, fikirler',
          isDark: isDark,
        ),
        const SizedBox(height: 16),
        _FeatureRow(
          icon: Icons.calendar_month_outlined,
          title: 'Ajanda',
          subtitle: 'Tarih, etkinlik, görev takibi',
          isDark: isDark,
        ),
        const SizedBox(height: 16),
        _FeatureRow(
          icon: Icons.photo_album_outlined,
          title: 'Scrapbook',
          subtitle: 'Fotoğraf, sticker, kolaj',
          isDark: isDark,
        ),
      ],
    );
  }

  Widget _buildTypeStep(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ne oluşturmak\nistersiniz?',
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w800,
            color: isDark ? Colors.white : AppColors.textDark,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Dilediğiniz zaman daha fazla ekleyebilirsiniz.',
          style: TextStyle(
            fontSize: 14,
            color: isDark ? Colors.white38 : AppColors.textLight,
          ),
        ),
        const SizedBox(height: 32),
        Expanded(
          child: Column(
            children: NotebookType.values.map((type) {
              final selected = _selectedType == type;
              return GestureDetector(
                onTap: () => setState(() => _selectedType = type),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.agAccent.withValues(alpha: isDark ? 0.2 : 0.08)
                        : (isDark ? AppColors.agCard : Colors.white),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: selected ? AppColors.agAccent : (isDark ? AppColors.agBorder : AppColors.paperGrid),
                      width: selected ? 2 : 1,
                    ),
                    boxShadow: selected
                        ? [BoxShadow(color: AppColors.agAccent.withValues(alpha: 0.2), blurRadius: 16, offset: const Offset(0, 4))]
                        : null,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          gradient: selected
                              ? LinearGradient(colors: [AppColors.agAccent, AppColors.agAccentLight])
                              : null,
                          color: selected ? null : (isDark ? AppColors.agSurface : AppColors.paperCream),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Center(
                          child: Text(type.emoji, style: const TextStyle(fontSize: 26)),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              type.label,
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: selected
                                    ? AppColors.agAccent
                                    : (isDark ? Colors.white : AppColors.textDark),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              type.description,
                              style: TextStyle(
                                fontSize: 13,
                                color: isDark ? Colors.white38 : AppColors.textLight,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (selected)
                        const Icon(Icons.check_circle, color: AppColors.agAccent, size: 24),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildNameStep(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Defterinize bir\nisim verin',
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w800,
            color: isDark ? Colors.white : AppColors.textDark,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 32),
        // Defter önizleme
        Center(
          child: GestureDetector(
            child: Container(
              width: 140,
              height: 180,
              decoration: BoxDecoration(
                color: _notebookColors[_selectedColor],
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(color: _notebookColors[_selectedColor].withValues(alpha: 0.4), blurRadius: 20, offset: const Offset(4, 8)),
                  const BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(2, 4)),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(_selectedType?.emoji ?? '📔', style: const TextStyle(fontSize: 40)),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      _nameController.text.isEmpty ? 'Defterim' : _nameController.text,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        shadows: [Shadow(color: Colors.black38, blurRadius: 4)],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 32),
        // İsim alanı
        TextField(
          controller: _nameController,
          onChanged: (_) => setState(() {}),
          autofocus: true,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : AppColors.textDark,
          ),
          decoration: InputDecoration(
            hintText: 'Defter adı...',
            hintStyle: TextStyle(color: isDark ? Colors.white30 : AppColors.textLight),
            filled: true,
            fillColor: isDark ? AppColors.agCard : Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: isDark ? AppColors.agBorder : AppColors.paperGrid),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: isDark ? AppColors.agBorder : AppColors.paperGrid),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.agAccent, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
        const SizedBox(height: 24),
        // Renk seçici
        Text(
          'Kapak rengi',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white54 : AppColors.textMedium,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: List.generate(_notebookColors.length, (i) {
            final selected = i == _selectedColor;
            return GestureDetector(
              onTap: () => setState(() => _selectedColor = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: selected ? 38 : 32,
                height: selected ? 38 : 32,
                decoration: BoxDecoration(
                  color: _notebookColors[i],
                  shape: BoxShape.circle,
                  border: selected ? Border.all(color: Colors.white, width: 2.5) : null,
                  boxShadow: selected
                      ? [BoxShadow(color: _notebookColors[i].withValues(alpha: 0.5), blurRadius: 8)]
                      : null,
                ),
                child: selected
                    ? const Icon(Icons.check, size: 18, color: Colors.white)
                    : null,
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildButtons(bool isDark) {
    return Row(
      children: [
        if (_step > 0)
          TextButton(
            onPressed: _prevStep,
            style: TextButton.styleFrom(
              foregroundColor: isDark ? Colors.white54 : AppColors.textMedium,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            ),
            child: const Text('Geri', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          ),
        const Spacer(),
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          child: ElevatedButton(
            onPressed: (_step == 1 && _selectedType == null) ? null : (_isCreating ? null : _nextStep),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.agAccent,
              foregroundColor: Colors.white,
              disabledBackgroundColor: AppColors.agAccent.withValues(alpha: 0.3),
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              elevation: 4,
              shadowColor: AppColors.agAccent.withValues(alpha: 0.4),
            ),
            child: _isCreating
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : Text(
                    _step == 2 ? 'Başla! ✨' : 'Devam Et',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
          ),
        ),
      ],
    );
  }
}

// ─── Yardımcı Widget ────────────────────────────────────

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isDark;

  const _FeatureRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.agAccent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppColors.agAccent, size: 22),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : AppColors.textDark,
              ),
            ),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 13,
                color: isDark ? Colors.white38 : AppColors.textLight,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
