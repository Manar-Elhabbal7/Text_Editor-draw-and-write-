import 'package:flutter/material.dart';

class EditorToolbar extends StatelessWidget {
  final VoidCallback onIncreaseSize;
  final VoidCallback onDecreaseSize;
  final double currentSize;

  const EditorToolbar({
    super.key,
    required this.onIncreaseSize,
    required this.onDecreaseSize,
    required this.currentSize,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade400),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            "Size",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.remove, size: 20),
            onPressed: onDecreaseSize,
            tooltip: "Decrease",
          ),
          Text(
            currentSize.toInt().toString(),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add, size: 20),
            onPressed: onIncreaseSize,
            tooltip: "Increase",
          ),
        ],
      ),
    );
  }
}
