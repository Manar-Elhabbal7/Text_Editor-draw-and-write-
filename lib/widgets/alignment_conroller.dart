import 'package:flutter/material.dart';

BoxDecoration _toolbarBoxDecoration() => BoxDecoration(
      border: Border.all(color: Colors.grey.shade400, width: 1.5),
      borderRadius: BorderRadius.circular(12),
      color: Colors.white,
    );

class AlignmentController extends StatelessWidget {
  final TextAlign currentAlign;
  final ValueChanged<TextAlign> onAlign;

  const AlignmentController({
    super.key,
    required this.currentAlign,
    required this.onAlign,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: _toolbarBoxDecoration(),
      child: Row(
        children: [
          const Text("Align", style: TextStyle(fontWeight: FontWeight.bold)),
          IconButton(
              icon: const Icon(Icons.format_align_left),
              onPressed: () => onAlign(TextAlign.left)),
          IconButton(
              icon: const Icon(Icons.format_align_center),
              onPressed: () => onAlign(TextAlign.center)),
          IconButton(
              icon: const Icon(Icons.format_align_right),
              onPressed: () => onAlign(TextAlign.right)),
          IconButton(
              icon: const Icon(Icons.format_align_justify),
              onPressed: () => onAlign(TextAlign.justify)),
        ],
      ),
    );
  }
}
