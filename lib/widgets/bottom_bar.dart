import 'package:flutter/material.dart';
import 'package:texteditor/widgets/font_size_controllor.dart';
import 'package:texteditor/widgets/format_text_controllor.dart';

class EditorToolbar extends StatelessWidget {
  final VoidCallback onIncreaseSize;
  final VoidCallback onDecreaseSize;
  final double currentSize;
  final VoidCallback onAlign;
  final VoidCallback onHighlight;
  final VoidCallback onTextColor;
  final VoidCallback onCopy;
  final VoidCallback onRestore;

  const EditorToolbar({
    super.key,
    required this.onIncreaseSize,
    required this.onDecreaseSize,
    required this.currentSize,
    required this.onAlign,
    required this.onHighlight,
    required this.onTextColor,
    required this.onCopy,
    required this.onRestore
    , required FormatTextController formatTextController,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      alignment: WrapAlignment.spaceBetween,
      children: [
        FontSizeController(
          onIncrease: onIncreaseSize,
          onDecrease: onDecreaseSize,
          currentSize: currentSize,
        ),
        
        IconButton(tooltip : 'Alignment',icon: const Icon(Icons.format_align_center), onPressed: onAlign),
        IconButton(tooltip : 'Highlight',icon: const Icon(Icons.highlight), onPressed: onHighlight),
        IconButton(tooltip : 'Text color',icon: const Icon(Icons.color_lens), onPressed: onTextColor),
        IconButton(tooltip : 'Copy',icon: const Icon(Icons.copy), onPressed: onCopy),
        IconButton(tooltip : 'Restore background',icon: const Icon(Icons.restore), onPressed: onRestore),
      ],
    );
  }
}
