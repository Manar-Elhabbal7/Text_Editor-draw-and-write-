import 'package:flutter/material.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';

class Editor extends StatefulWidget {
  const Editor({super.key});

  @override
  State<Editor> createState() => _EditorState();
}

class _EditorState extends State<Editor> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 2,
        title: const Text(
          "Text Editor",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.delete, color: Colors.black54),
          tooltip: 'Remove all',
          onPressed: () {
            // TODO: recycle bin logic
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.format_color_fill, color: Colors.black54),
            tooltip: 'Background',
            onPressed: () {
              // TODO: background change logic
            },
          ),
          IconButton(
            icon: const Icon(Icons.undo, color: Colors.black54),
            tooltip: 'Undo',
            onPressed: () {
              // TODO: undo logic
            },
          ),
          IconButton(
            icon: const Icon(Icons.redo, color: Colors.black54),
            tooltip: 'Redo',
            onPressed: () {
              // TODO: redo logic
            },
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'new') {
                // TODO: new page logic
              } else if (value == 'save') {
                // TODO: save page logic
              } else if (value == 'all') {
                // TODO: show all pages logic
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'new', child: Text('New Page')),
              PopupMenuItem(value: 'save', child: Text('Save Page')),
              PopupMenuItem(value: 'all', child: Text('All Pages')),
            ],
          ),
        ],
      ),

      // ✅ Animated Floating Action Button (SpeedDial)
      floatingActionButton: SpeedDial(
        icon: Icons.add,
        activeIcon: Icons.close,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black54,
        overlayColor: Colors.black,
        overlayOpacity: 0.4,
        spacing: 12,
        spaceBetweenChildren: 12,
        children: [
          SpeedDialChild(
            child: const Icon(Icons.text_fields, color: Colors.black54),
            backgroundColor: Colors.white,
            
            onTap: () {
              // TODO: text logic
            },
          ),
          SpeedDialChild(
            child: const Icon(Icons.brush, color: Colors.black54),
            backgroundColor: Colors.white,
            
            onTap: () {
              // TODO: brush logic
            },
          ),
        ],
      ),

      bottomNavigationBar: BottomAppBar(
        color: Colors.white,
        shape: const CircularNotchedRectangle(),
        elevation: 4,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.text_increase, color: Colors.black54),
                tooltip: 'Increase Size',
                onPressed: () {
                  // TODO: increase font size
                },
              ),
              IconButton(
                icon: const Icon(Icons.text_decrease, color: Colors.black54),
                tooltip: 'Decrease Size',
                onPressed: () {
                  // TODO: decrease font size
                },
              ),
              IconButton(
                icon: const Icon(Icons.format_bold, color: Colors.black54),
                tooltip: 'Bold',
                onPressed: () {
                  // TODO: bold style
                },
              ),
              IconButton(
                icon: const Icon(Icons.format_align_center, color: Colors.black54),
                tooltip: 'Alignment',
                onPressed: () {
                  // TODO: text alignment
                },
              ),
              IconButton(
                icon: const Icon(Icons.highlight, color: Colors.black54),
                tooltip: 'Highlight',
                onPressed: () {
                  // TODO: highlight text
                },
              ),
              IconButton(
                icon: const Icon(Icons.copy, color: Colors.black54),
                tooltip: 'Copy',
                onPressed: () {
                  // TODO: copy text
                },
              ),
              IconButton(
                icon: const Icon(Icons.refresh, color: Colors.black54),
                tooltip: 'Restore Default',
                onPressed: () {
                  // TODO: restore default
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
