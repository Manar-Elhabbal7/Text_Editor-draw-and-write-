import 'package:flutter/material.dart';

BoxDecoration _toolbarBoxDecoration() => BoxDecoration(
      border: Border.all(color: Colors.grey.shade400, width: 1.5),
      borderRadius: BorderRadius.circular(12),
      color: Colors.white,
    );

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
      decoration: _toolbarBoxDecoration(),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text("Size", style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(width: 6),
          IconButton(
            icon: const Icon(Icons.remove, size: 18),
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
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add, size: 18),
            onPressed: onIncrease,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }
}