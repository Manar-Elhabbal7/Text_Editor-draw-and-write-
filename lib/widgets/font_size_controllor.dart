import 'package:flutter/material.dart';


BoxDecoration _toolbarBoxDecoration() => BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(12),
  boxShadow: [
    BoxShadow(
      color: Colors.grey.withOpacity(0.2),
      spreadRadius: 1,
      blurRadius: 4,
      offset: const Offset(0, 2),
    ),
  ],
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

  
  Widget _buildSizeButton({
    required IconData icon,
    required VoidCallback onPressed,
    required String tooltip,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent, 
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            
            padding: const EdgeInsets.all(4.0),
            child: Icon(
              icon,
              size: 20, 
              color: Colors.black87,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: _toolbarBoxDecoration(),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            "Size", 
            style: TextStyle(
              fontWeight: FontWeight.w600, 
              fontSize: 15,
              color: Colors.black87,
            ),
          ),
          const SizedBox(width: 8),

          
          _buildSizeButton(
            icon: Icons.remove,
            onPressed: onDecrease,
            tooltip: 'Decrease Font Size',
          ),

          
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), 
            decoration: BoxDecoration(
              color: Colors.blue.shade50, 
              borderRadius: BorderRadius.circular(8), 
            ),
            child: Text(
              currentSize.toInt().toString(),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16, 
                color: Colors.blue.shade700, 
              ),
            ),
          ),

          _buildSizeButton(
            icon: Icons.add,
            onPressed: onIncrease,
            tooltip: 'Increase Font Size',
          ),
        ],
      ),
    );
  }
}