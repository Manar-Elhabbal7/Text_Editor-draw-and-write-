import 'package:flutter/material.dart';

class FontSizeController extends StatelessWidget {
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;
  final double currentSize;

  const FontSizeController({
    super.key,
    required this.onIncrease,
    required this.onDecrease,
    required this.currentSize,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade400, width: 1.5),
        borderRadius: BorderRadius.circular(12),
        color: Colors.white,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            "Size",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.remove, size: 20, color: Colors.black87),
            onPressed: onDecrease,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 6),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              currentSize.toInt().toString(),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add, size: 20, color: Colors.black87),
            onPressed: onIncrease,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }
}

class EditorToolbar extends StatelessWidget {
  final VoidCallback onIncreaseSize;
  final VoidCallback onDecreaseSize;
  final double currentSize;

  final VoidCallback onStyle;
  final VoidCallback onAlign;
  final VoidCallback onHighlight;
  final VoidCallback onFont;
  final VoidCallback onTextColor;
  final VoidCallback onCopy;
  final VoidCallback onRestore;

  const EditorToolbar({
    super.key,
    required this.onIncreaseSize,
    required this.onDecreaseSize,
    required this.currentSize,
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
        FontSizeController(
          onIncrease: onIncreaseSize,
          onDecrease: onDecreaseSize,
          currentSize: currentSize,
        ),
        IconButton(tooltip : 'Format',icon: const Icon(Icons.format_bold), onPressed: onStyle),
        IconButton(tooltip : 'Alignment',icon: const Icon(Icons.format_align_center), onPressed: onAlign),
        IconButton(tooltip : 'Highlight',icon: const Icon(Icons.highlight), onPressed: onHighlight),
        IconButton(tooltip : 'Text color',icon: const Icon(Icons.color_lens), onPressed: onTextColor),
        IconButton(tooltip : 'Copy',icon: const Icon(Icons.copy), onPressed: onCopy),
        IconButton(tooltip : 'Restore background',icon: const Icon(Icons.restore), onPressed: onRestore),
      ],
    );
  }
}
