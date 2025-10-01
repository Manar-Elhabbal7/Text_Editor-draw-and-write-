import 'package:flutter/material.dart';

class EditorToolbar extends StatelessWidget {
  final VoidCallback onSize;
  final VoidCallback onStyle;
  final VoidCallback onAlign;
  final VoidCallback onHighlight;
  final VoidCallback onFont;
  final VoidCallback onTextColor;
  final VoidCallback onCopy;
  final VoidCallback onRestore;

  const EditorToolbar({
    super.key,
    required this.onSize,
    required this.onStyle,
    required this.onAlign,
    required this.onHighlight,
    required this.onFont,
    required this.onTextColor,
    required this.onCopy,
    required this.onRestore,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12, 
      runSpacing: 8, 
      alignment: WrapAlignment.spaceBetween,
      children: [
        IconButton(icon: const Icon(Icons.format_size), onPressed: onFont),
        IconButton(icon: const Icon(Icons.format_bold), onPressed: onStyle),
        IconButton(icon: const Icon(Icons.format_align_center), onPressed: onAlign),
        IconButton(icon: const Icon(Icons.highlight), onPressed: onHighlight),
        IconButton(icon: const Icon(Icons.color_lens), onPressed: onTextColor),
        IconButton(icon: const Icon(Icons.copy), onPressed: onCopy),
        IconButton(icon: const Icon(Icons.restore), onPressed: onRestore),
      ],
    );
  }
}
