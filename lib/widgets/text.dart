import 'package:flutter/material.dart';

class TextDialog extends StatefulWidget {
  final Function(String) onSubmit;

  const TextDialog({super.key, required this.onSubmit});

  @override
  State<TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<TextDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Enter Text"),
      content: TextField(
        controller: _controller,
        decoration: const InputDecoration(hintText: "Write something..."),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: () {
            widget.onSubmit(_controller.text);
            Navigator.pop(context);
          },
          child: const Text("OK"),
        ),
      ],
    );
  }
}
