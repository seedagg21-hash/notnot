/// Metin kutusu widget — canvas üzerinde sürüklenebilir metin alanı.
/// Tıklayınca düzenleme modu, sürükleyerek taşıma.
library;

import 'package:flutter/material.dart';
import 'package:planner_app/features/planner/domain/entities/planner_entities.dart';

/// Canvas üzerinde konumlanabilen metin kutusu
class TextItemWidget extends StatefulWidget {
  final TextItem item;
  final ValueChanged<TextItem> onUpdate;
  final VoidCallback onDelete;

  const TextItemWidget({
    super.key,
    required this.item,
    required this.onUpdate,
    required this.onDelete,
  });

  @override
  State<TextItemWidget> createState() => _TextItemWidgetState();
}

class _TextItemWidgetState extends State<TextItemWidget> {
  late double _x, _y;
  bool _isEditing = false;
  late TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _x = widget.item.x;
    _y = widget.item.y;
    _textController = TextEditingController(text: widget.item.text);
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant TextItemWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item != widget.item) {
      _x = widget.item.x;
      _y = widget.item.y;
      if (!_isEditing) {
        _textController.text = widget.item.text;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Positioned(
      left: _x,
      top: _y,
      child: GestureDetector(
        onDoubleTap: () {
          setState(() => _isEditing = true);
        },
        onPanUpdate: (details) {
          if (!_isEditing) {
            setState(() {
              _x += details.delta.dx;
              _y += details.delta.dy;
            });
          }
        },
        onPanEnd: (_) {
          if (!_isEditing) {
            widget.onUpdate(widget.item.copyWith(x: _x, y: _y));
          }
        },
        child: Container(
          width: widget.item.width,
          constraints: BoxConstraints(
            minHeight: widget.item.height,
            minWidth: 100,
          ),
          decoration: BoxDecoration(
            border: _isEditing
                ? Border.all(color: theme.colorScheme.primary, width: 1.5)
                : Border.all(color: Colors.transparent),
            borderRadius: BorderRadius.circular(4),
            color: _isEditing
                ? theme.colorScheme.surface.withValues(alpha: 0.8)
                : Colors.transparent,
          ),
          child: Stack(
            children: [
              // Metin alanı
              if (_isEditing)
                Padding(
                  padding: const EdgeInsets.all(4),
                  child: TextField(
                    controller: _textController,
                    autofocus: true,
                    maxLines: null,
                    style: TextStyle(
                      fontSize: widget.item.fontSize,
                      color: Color(widget.item.color),
                      fontWeight: widget.item.bold ? FontWeight.bold : FontWeight.normal,
                      fontStyle: widget.item.italic ? FontStyle.italic : FontStyle.normal,
                    ),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      isDense: true,
                      hintText: 'Metin yazın...',
                    ),
                    onChanged: (text) {
                      widget.onUpdate(widget.item.copyWith(text: text));
                    },
                    onSubmitted: (_) {
                      setState(() => _isEditing = false);
                      widget.onUpdate(widget.item.copyWith(text: _textController.text));
                    },
                    onTapOutside: (_) {
                      setState(() => _isEditing = false);
                      widget.onUpdate(widget.item.copyWith(text: _textController.text));
                    },
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.all(4),
                  child: Text(
                    widget.item.text.isEmpty ? 'Metin yazın...' : widget.item.text,
                    style: TextStyle(
                      fontSize: widget.item.fontSize,
                      color: widget.item.text.isEmpty
                          ? theme.colorScheme.onSurface.withValues(alpha: 0.3)
                          : Color(widget.item.color),
                      fontWeight: widget.item.bold ? FontWeight.bold : FontWeight.normal,
                      fontStyle: widget.item.italic ? FontStyle.italic : FontStyle.normal,
                    ),
                  ),
                ),

              // Silme butonu (düzenleme modunda)
              if (_isEditing)
                Positioned(
                  right: -4,
                  top: -4,
                  child: InkWell(
                    onTap: widget.onDelete,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close, size: 12, color: Colors.white),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
