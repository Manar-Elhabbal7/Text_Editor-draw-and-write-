import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:flutter/material.dart';

Future<Color?> showAppColorPicker(BuildContext context, {Color initialColor = Colors.white}) async {
  Color pickerColor = initialColor;

  return await showDialog<Color>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Pick a color'),
        content: SingleChildScrollView(
          child: ColorPicker(
            borderColor: pickerColor,
            onColorChanged: (color) {
              pickerColor = color;
            },
            
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, null),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, pickerColor),
            child: const Text("Select"),
          ),
        ],
      );
    },
  );
}
