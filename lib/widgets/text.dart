import 'package:flutter/material.dart';

class TextDialog extends StatefulWidget {
  final String? initialText; // النص اللي ييجي من العنصر المحدد
  final Function(String) onSubmit;

  const TextDialog({
    super.key,
    this.initialText,
    required this.onSubmit,
  });

  @override
  State<TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<TextDialog> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    // حط القيمة اللي جت من initialText لو موجودة
    _controller = TextEditingController(text: widget.initialText ?? "");
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.initialText == null ? "Enter Text" : "Edit Text"),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(hintText: "Write something..."),
        onSubmitted: (value) { // كمان يحفظ لما تضغط Enter
          widget.onSubmit(value);
          Navigator.pop(context);
        },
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
