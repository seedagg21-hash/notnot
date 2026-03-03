/// Sticker seçici — alt sayfa olarak açılır.
/// Asset sticker'lar + galeriden görsel seçme.
library;

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

/// Sticker seçici widget
class StickerPicker extends StatelessWidget {
  /// assetPath veya filePath döner
  final void Function(String? assetPath, String? filePath) onStickerSelected;

  const StickerPicker({super.key, required this.onStickerSelected});

  /// Mevcut asset sticker'lar
  static const _assetStickers = [
    {'name': 'Yıldız', 'icon': Icons.star, 'color': Color(0xFFFFD700), 'path': 'assets/stickers/star.svg'},
    {'name': 'Kalp', 'icon': Icons.favorite, 'color': Color(0xFFFF6B8A), 'path': 'assets/stickers/heart.svg'},
    {'name': 'Onay', 'icon': Icons.check_box, 'color': Color(0xFF4CAF50), 'path': 'assets/stickers/checkbox.svg'},
    {'name': 'Ok', 'icon': Icons.arrow_forward, 'color': Color(0xFF333333), 'path': 'assets/stickers/arrow.svg'},
    {'name': 'İşaret', 'icon': Icons.bookmark, 'color': Color(0xFFFFEB3B), 'path': 'assets/stickers/tape.svg'},
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Başlık
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '🎨 Sticker Ekle',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Asset sticker'lar
          Text(
            'Hazır Stickerlar',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: _assetStickers.map((s) {
              return InkWell(
                onTap: () {
                  onStickerSelected(s['path'] as String, null);
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: theme.dividerColor),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        s['icon'] as IconData,
                        color: s['color'] as Color,
                        size: 28,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        s['name'] as String,
                        style: const TextStyle(fontSize: 9),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 8),

          // Galeriden seç
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _pickFromGallery(context),
              icon: const Icon(Icons.photo_library),
              label: const Text('Galeriden Görsel Seç'),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  /// Galeriden fotoğraf seç
  Future<void> _pickFromGallery(BuildContext context) async {
    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        onStickerSelected(null, image.path);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Görsel seçilemedi: $e')),
        );
      }
    }
  }
}
