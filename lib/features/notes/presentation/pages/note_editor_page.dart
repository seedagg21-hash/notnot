/// Gelişmiş Not Editörü — Zengin metin, fotoğraf, renk çemberi, font boyutu.
library;

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:planner_app/core/constants/app_constants.dart';
import 'package:planner_app/core/theme/app_theme.dart';
import 'package:planner_app/features/planner/domain/entities/planner_entities.dart';
import 'package:planner_app/features/planner/presentation/controllers/planner_providers.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();
final _picker = ImagePicker();

class NoteEditorPage extends ConsumerStatefulWidget {
  final NoteItem? note;
  final String notebookId;
  final Color accentColor;

  const NoteEditorPage({
    super.key,
    this.note,
    this.notebookId = 'default',
    this.accentColor = AppColors.agAccent,
  });

  @override
  ConsumerState<NoteEditorPage> createState() => _NoteEditorPageState();
}

class _NoteEditorPageState extends ConsumerState<NoteEditorPage> {
  late TextEditingController _titleCtrl;
  late TextEditingController _contentCtrl;
  late String _category;
  late int _colorIndex;
  late List<String> _imagePaths;
  bool _hasChanges = false;
  bool _isSaving = false;
  bool _showFormatBar = true;

  // Formatlama durumu
  double _fontSize = 15;
  Color _textColor = AppColors.textDark;
  bool _bold = false;
  bool _italic = false;
  bool _underline = false;
  String _lineStyle = 'normal'; // normal, bullet, numbered

  @override
  void initState() {
    super.initState();
    final note = widget.note;
    _titleCtrl = TextEditingController(text: note?.title ?? '');
    _contentCtrl = TextEditingController(text: note?.content ?? '');
    _category = note?.category ?? AppConstants.noteCategories.first;
    _colorIndex = note?.colorIndex ?? 0;
    _imagePaths = note?.imagePaths.toList() ?? [];

    _titleCtrl.addListener(() => setState(() => _hasChanges = true));
    _contentCtrl.addListener(() => setState(() => _hasChanges = true));
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  Color get _accent => widget.accentColor;
  Color get _noteColor => AppColors.categoryColors[_colorIndex.clamp(0, AppColors.categoryColors.length - 1)];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isNew = widget.note == null;

    return Scaffold(
      backgroundColor: isDark ? AppColors.agBackground : const Color(0xFFFAF8F4),
      appBar: _buildAppBar(isDark, isNew),
      body: Column(
        children: [
          // Format Bar
          if (_showFormatBar) _buildFormatBar(isDark),
          // Meta bar (renk + kategori)
          _buildMetaBar(isDark),
          const Divider(height: 1),
          // Editör
          Expanded(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                    child: TextField(
                      controller: _titleCtrl,
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : AppColors.textDark,
                        height: 1.3,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Başlık...',
                        hintStyle: TextStyle(
                          color: isDark ? Colors.white24 : AppColors.textLight,
                          fontSize: 26, fontWeight: FontWeight.w800,
                        ),
                        border: InputBorder.none,
                      ),
                      maxLines: 2, minLines: 1,
                    ),
                  ),
                ),
                // Görseller
                if (_imagePaths.isNotEmpty)
                  SliverToBoxAdapter(child: _buildImageStrip(isDark)),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                    child: TextField(
                      controller: _contentCtrl,
                      style: TextStyle(
                        fontSize: _fontSize,
                        fontWeight: _bold ? FontWeight.bold : FontWeight.normal,
                        fontStyle: _italic ? FontStyle.italic : FontStyle.normal,
                        decoration: _underline ? TextDecoration.underline : null,
                        color: _textColor,
                        height: 1.8,
                      ),
                      decoration: InputDecoration(
                        hintText: _hintText(),
                        hintStyle: TextStyle(
                          color: isDark ? Colors.white24 : AppColors.textLight,
                          fontSize: _fontSize, height: 1.8,
                        ),
                        border: InputBorder.none,
                      ),
                      maxLines: null,
                      minLines: 15,
                      keyboardType: TextInputType.multiline,
                    ),
                  ),
                ),
              ],
            ),
          ),
          _buildBottomBar(isDark),
        ],
      ),
    );
  }

  String _hintText() {
    switch (_category) {
      case 'Ders Notu': return 'Ders notlarını buraya yaz...\n• Konu başlığı\n• Önemli noktalar\n• Örnekler';
      case 'Günlük': return 'Bugün nasıl hissediyorsun?\n\n...';
      case 'Fikir': return 'Aklındaki fikirleri yaz...\n💡';
      default: return 'Notunu buraya yaz...';
    }
  }

  AppBar _buildAppBar(bool isDark, bool isNew) {
    return AppBar(
      backgroundColor: isDark ? AppColors.agBackground : const Color(0xFFFAF8F4),
      foregroundColor: isDark ? Colors.white : AppColors.textDark,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: _handleBack,
      ),
      title: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 6,
        width: 80,
        decoration: BoxDecoration(
          color: _accent.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(3),
        ),
      ),
      actions: [
        // Format bar toggle
        IconButton(
          icon: Icon(_showFormatBar ? Icons.text_format : Icons.text_format_outlined, size: 20),
          onPressed: () => setState(() => _showFormatBar = !_showFormatBar),
          tooltip: 'Format Araçları',
        ),
        // Fotoğraf ekle
        IconButton(
          icon: const Icon(Icons.image_outlined, size: 20),
          onPressed: _pickImage,
          tooltip: 'Fotoğraf Ekle',
        ),
        // Kaydet
        if (_hasChanges || isNew)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilledButton(
              onPressed: _isSaving ? null : _saveNote,
              style: FilledButton.styleFrom(
                backgroundColor: _accent,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                minimumSize: const Size(0, 36),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: _isSaving
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Kaydet', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
            ),
          ),
        if (!isNew && !_hasChanges)
          IconButton(
            icon: const Icon(Icons.delete_outline, size: 20),
            onPressed: _confirmDelete,
          ),
      ],
    );
  }

  Widget _buildFormatBar(bool isDark) {
    return Container(
      height: 44,
      color: isDark ? AppColors.agSurface : Colors.white,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            // Kalın
            _FormatButton(
              icon: Icons.format_bold,
              active: _bold,
              onTap: () => setState(() => _bold = !_bold),
              activeColor: _accent,
            ),
            // İtalik
            _FormatButton(
              icon: Icons.format_italic,
              active: _italic,
              onTap: () => setState(() => _italic = !_italic),
              activeColor: _accent,
            ),
            // Altı çizili
            _FormatButton(
              icon: Icons.format_underline,
              active: _underline,
              onTap: () => setState(() => _underline = !_underline),
              activeColor: _accent,
            ),
            const VerticalDivider(width: 16, indent: 8, endIndent: 8),
            // Font küçült
            _FormatButton(
              icon: Icons.text_decrease,
              active: false,
              onTap: () => setState(() => _fontSize = (_fontSize - 1).clamp(10, 32)),
              activeColor: _accent,
            ),
            // Font boyutu göstergesi
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isDark ? AppColors.agCard : AppColors.paperCream,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text('${_fontSize.toInt()}px',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white54 : AppColors.textMedium)),
            ),
            // Font büyüt
            _FormatButton(
              icon: Icons.text_increase,
              active: false,
              onTap: () => setState(() => _fontSize = (_fontSize + 1).clamp(10, 32)),
              activeColor: _accent,
            ),
            const VerticalDivider(width: 16, indent: 8, endIndent: 8),
            // Metin rengi
            GestureDetector(
              onTap: _showTextColorPicker,
              child: Container(
                width: 28, height: 28,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: _textColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: isDark ? AppColors.agBorder : AppColors.paperGrid, width: 2),
                ),
              ),
            ),
            const VerticalDivider(width: 16, indent: 8, endIndent: 8),
            // Madde işaretleri
            _FormatButton(
              icon: Icons.format_list_bulleted,
              active: _lineStyle == 'bullet',
              onTap: () {
                setState(() => _lineStyle = _lineStyle == 'bullet' ? 'normal' : 'bullet');
                if (_lineStyle == 'bullet') {
                  final text = _contentCtrl.text;
                  if (text.isEmpty || text.endsWith('\n')) {
                    _contentCtrl.text = '$text• ';
                  } else {
                    _contentCtrl.text = '$text\n• ';
                  }
                  _contentCtrl.selection = TextSelection.fromPosition(
                    TextPosition(offset: _contentCtrl.text.length),
                  );
                }
              },
              activeColor: _accent,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetaBar(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: isDark ? AppColors.agSurface : Colors.white,
      child: Row(
        children: [
          // Renk çemberleri
          SizedBox(
            height: 26,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              shrinkWrap: true,
              itemCount: AppColors.categoryColors.length,
              itemBuilder: (ctx, i) {
                final color = AppColors.categoryColors[i];
                final sel = i == _colorIndex;
                return GestureDetector(
                  onTap: () => setState(() { _colorIndex = i; _hasChanges = true; }),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: AppConstants.animFast),
                    width: sel ? 26 : 20, height: sel ? 26 : 20,
                    margin: EdgeInsets.only(right: 6, top: sel ? 0 : 3),
                    decoration: BoxDecoration(
                      color: color, shape: BoxShape.circle,
                      border: sel ? Border.all(color: isDark ? Colors.white : AppColors.textDark, width: 2) : null,
                      boxShadow: sel ? [BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 6)] : null,
                    ),
                  ),
                );
              },
            ),
          ),
          const Spacer(),
          // Kategori seçici
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isDark ? AppColors.agCard : AppColors.paperCream,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: _noteColor.withValues(alpha: 0.4)),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _category,
                dropdownColor: isDark ? AppColors.agSurface : Colors.white,
                isDense: true,
                style: TextStyle(fontSize: 12, color: isDark ? Colors.white70 : AppColors.textMedium, fontWeight: FontWeight.w600),
                icon: Icon(Icons.keyboard_arrow_down, size: 16, color: isDark ? Colors.white38 : AppColors.textLight),
                items: AppConstants.noteCategories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (v) { if (v != null) setState(() { _category = v; _hasChanges = true; }); },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageStrip(bool isDark) {
    return SizedBox(
      height: 130,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
        itemCount: _imagePaths.length,
        itemBuilder: (ctx, i) {
          return Stack(
            children: [
              Container(
                width: 110, height: 110,
                margin: const EdgeInsets.only(right: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 6, offset: const Offset(0, 2))],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(File(_imagePaths[i]), fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(color: AppColors.paperGrid,
                      child: const Icon(Icons.broken_image, color: Colors.grey))),
                ),
              ),
              Positioned(
                top: 4, right: 14,
                child: GestureDetector(
                  onTap: () => setState(() { _imagePaths.removeAt(i); _hasChanges = true; }),
                  child: Container(
                    width: 22, height: 22,
                    decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                    child: const Icon(Icons.close, size: 13, color: Colors.white),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBottomBar(bool isDark) {
    final wordCount = _contentCtrl.text.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
    final charCount = _contentCtrl.text.length;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.agSurface : Colors.white,
        border: Border(top: BorderSide(color: isDark ? AppColors.agBorder : AppColors.paperGrid)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('$wordCount kelime  ·  $charCount karakter',
            style: TextStyle(fontSize: 11, color: isDark ? Colors.white24 : AppColors.textLight)),
          if (_imagePaths.isNotEmpty) ...[
            const Text('  ·  '),
            Text('${_imagePaths.length} fotoğraf',
              style: TextStyle(fontSize: 11, color: isDark ? Colors.white24 : AppColors.textLight)),
          ],
        ],
      ),
    );
  }

  Future<void> _pickImage() async {
    try {
      final xfiles = await _picker.pickMultiImage(imageQuality: 85);
      if (xfiles.isNotEmpty) {
        setState(() {
          _imagePaths.addAll(xfiles.map((f) => f.path));
          _hasChanges = true;
        });
      }
    } catch (_) {}
  }

  void _showTextColorPicker() {
    Color temp = _textColor;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Metin Rengi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: HueRingPicker(
            pickerColor: temp,
            onColorChanged: (c) => temp = c,
            enableAlpha: false,
            displayThumbColor: true,
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('İptal')),
          FilledButton(
            onPressed: () { setState(() => _textColor = temp); Navigator.pop(ctx); },
            child: const Text('Seç'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveNote() async {
    if (_contentCtrl.text.trim().isEmpty && _titleCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen bir başlık veya içerik gir.')),
      );
      return;
    }
    setState(() => _isSaving = true);
    try {
      final now = DateTime.now();
      if (widget.note == null) {
        final newNote = NoteItem(
          id: _uuid.v4(),
          title: _titleCtrl.text.trim(),
          content: _contentCtrl.text.trim(),
          category: _category,
          colorIndex: _colorIndex,
          createdAt: now,
          updatedAt: now,
          imagePaths: _imagePaths,
          notebookId: widget.notebookId,
        );
        await ref.read(allNotesProvider.notifier).addNote(newNote);
      } else {
        final updated = widget.note!.copyWith(
          title: _titleCtrl.text.trim(),
          content: _contentCtrl.text.trim(),
          category: _category,
          colorIndex: _colorIndex,
          updatedAt: now,
          imagePaths: _imagePaths,
        );
        await ref.read(allNotesProvider.notifier).updateNote(updated);
      }
      if (mounted) {
        setState(() { _hasChanges = false; _isSaving = false; });
        if (Navigator.of(context).canPop()) Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
      }
    }
  }

  Future<void> _handleBack() async {
    if (!_hasChanges) { Navigator.of(context).pop(); return; }
    final save = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Kaydedilmemiş Değişiklikler'),
        content: const Text('Değişiklikleri kaydetmek istiyor musunuz?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Hayır')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Kaydet')),
        ],
      ),
    );
    if (save == true && mounted) {
      await _saveNote();
    } else if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _confirmDelete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Notu Sil'),
        content: const Text('Bu not kalıcı olarak silinecek.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('İptal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      await ref.read(allNotesProvider.notifier).deleteNote(widget.note!.id);
      if (mounted) Navigator.of(context).pop();
    }
  }
}

// ─── Format Butonu ────────────────────────────────────────

class _FormatButton extends StatelessWidget {
  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  final Color activeColor;

  const _FormatButton({
    required this.icon,
    required this.active,
    required this.onTap,
    required this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 34, height: 34,
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          color: active ? activeColor.withValues(alpha: 0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 18, color: active ? activeColor : (isDark ? Colors.white54 : AppColors.textMedium)),
      ),
    );
  }
}
