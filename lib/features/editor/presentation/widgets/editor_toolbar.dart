/// Gelişmiş araç çubuğu — Paper tarzı tam özellikli.
/// Kalem, kurşun kalem, marker, dolma kalem, fosforlu, silgi,
/// şekil, cetvel, metin, sticker, to-do araçları.
library;

import 'package:flutter/material.dart';
import 'package:planner_app/features/planner/domain/entities/planner_entities.dart';

/// Araç çubuğu
class EditorToolbar extends StatelessWidget {
  final ToolType currentTool;
  final ValueChanged<ToolType> onToolChanged;
  final VoidCallback onAddText;
  final VoidCallback onAddSticker;
  final VoidCallback? onAddTodo;
  final bool isVertical;

  const EditorToolbar({
    super.key,
    required this.currentTool,
    required this.onToolChanged,
    required this.onAddText,
    required this.onAddSticker,
    this.onAddTodo,
    this.isVertical = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final tools = [
      _ToolItem(Icons.edit, 'Kalem', ToolType.pen, currentTool == ToolType.pen, () => onToolChanged(ToolType.pen)),
      _ToolItem(Icons.create, 'Kurşun', ToolType.pencil, currentTool == ToolType.pencil, () => onToolChanged(ToolType.pencil)),
      _ToolItem(Icons.brush, 'Marker', ToolType.marker, currentTool == ToolType.marker, () => onToolChanged(ToolType.marker)),
      _ToolItem(Icons.gesture, 'Dolma Kalem', ToolType.fountainPen, currentTool == ToolType.fountainPen, () => onToolChanged(ToolType.fountainPen)),
      _ToolItem(Icons.highlight, 'Fosforlu', ToolType.highlighter, currentTool == ToolType.highlighter, () => onToolChanged(ToolType.highlighter)),
      _ToolItem(Icons.auto_fix_high, 'Silgi', ToolType.eraser, currentTool == ToolType.eraser, () => onToolChanged(ToolType.eraser)),
      _ToolItem(Icons.crop_square, 'Şekil', ToolType.shape, currentTool == ToolType.shape, () => onToolChanged(ToolType.shape)),
      _ToolItem(Icons.straighten, 'Cetvel', ToolType.ruler, currentTool == ToolType.ruler, () => onToolChanged(ToolType.ruler)),
      _ToolItem(Icons.text_fields, 'Metin', ToolType.textBox, currentTool == ToolType.textBox, () { onToolChanged(ToolType.textBox); onAddText(); }),
      _ToolItem(Icons.emoji_emotions_outlined, 'Sticker', ToolType.sticker, currentTool == ToolType.sticker, () { onToolChanged(ToolType.sticker); onAddSticker(); }),
    ];

    if (onAddTodo != null) {
      tools.add(_ToolItem(Icons.checklist, 'Görev', ToolType.pen, false, onAddTodo!));
    }

    if (isVertical) {
      return Container(
        width: 56,
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: theme.cardColor,
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(2, 0))],
        ),
        child: SingleChildScrollView(
          child: Column(
            children: tools.map((t) => _buildItem(t, theme, true)).toList(),
          ),
        ),
      );
    }

    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      decoration: BoxDecoration(
        color: theme.cardColor,
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 8, offset: const Offset(0, -2))],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: tools.map((t) => _buildItem(t, theme, false)).toList(),
        ),
      ),
    );
  }

  Widget _buildItem(_ToolItem item, ThemeData theme, bool vertical) {
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: vertical ? 2 : 0,
        horizontal: vertical ? 0 : 2,
      ),
      child: Tooltip(
        message: item.label,
        child: InkWell(
          onTap: item.onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: vertical ? 42 : null,
            height: vertical ? 42 : null,
            padding: vertical ? null : const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: item.isSelected ? theme.colorScheme.primary.withValues(alpha: 0.15) : Colors.transparent,
            ),
            child: vertical
                ? Icon(item.icon, size: 20, color: item.isSelected ? theme.colorScheme.primary : theme.colorScheme.onSurface.withValues(alpha: 0.6))
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(item.icon, size: 20, color: item.isSelected ? theme.colorScheme.primary : theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                      const SizedBox(height: 1),
                      Text(item.label, style: TextStyle(fontSize: 8, color: item.isSelected ? theme.colorScheme.primary : theme.colorScheme.onSurface.withValues(alpha: 0.5))),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _ToolItem {
  final IconData icon;
  final String label;
  final ToolType tool;
  final bool isSelected;
  final VoidCallback onTap;
  const _ToolItem(this.icon, this.label, this.tool, this.isSelected, this.onTap);
}
