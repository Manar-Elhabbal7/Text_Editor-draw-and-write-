import 'package:flutter/material.dart';

class AlignmentController extends StatelessWidget {
  final VoidCallback onLeft;
  final VoidCallback onCenter;
  final VoidCallback onRight;
  final TextAlign? currentAlignment; 

  const AlignmentController({
    super.key,
    required this.onLeft,
    required this.onCenter,
    required this.onRight,
    this.currentAlignment, 
  });

  @override
  Widget build(BuildContext context) {
    
    Widget buildAlignmentButton({
      required IconData icon,
      required VoidCallback onPressed,
      required TextAlign alignmentValue,
      required String tooltip,
    }) {
      final bool isActive = currentAlignment == alignmentValue;
      
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2.0),
        child: Tooltip(
          message: tooltip,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.all(4.0), 
              decoration: BoxDecoration(
                color: isActive ? Colors.blue.withOpacity(0.1) : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isActive ? Colors.blue : Colors.transparent,
                  width: 1,
                ),
              ),
              child: Icon(
                icon,
                size: 20,
                color: isActive ? Colors.blue : Colors.black87,
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4), 
      decoration: BoxDecoration(
        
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
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            "Align",
            style: TextStyle(
              fontWeight: FontWeight.w600, 
              fontSize: 15,
              color: Colors.black87,
            ),
          ),
          const SizedBox(width: 8),
          
          
          buildAlignmentButton(
            icon: Icons.format_align_left,
            onPressed: onLeft,
            alignmentValue: TextAlign.left,
            tooltip: 'Align Text Left',
          ),
          
          
          buildAlignmentButton(
            icon: Icons.format_align_center,
            onPressed: onCenter,
            alignmentValue: TextAlign.center,
            tooltip: 'Align Text Center',
          ),
          
          
          buildAlignmentButton(
            icon: Icons.format_align_right,
            onPressed: onRight,
            alignmentValue: TextAlign.right,
            tooltip: 'Align Text Right',
          ),
        ],
      ),
    );
  }
}