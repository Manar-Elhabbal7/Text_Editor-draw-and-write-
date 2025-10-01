import 'package:flutter/material.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:texteditor/widgets/bottom_bar.dart';
import 'package:texteditor/widgets/text.dart';

class Editor extends StatefulWidget {
  const Editor({super.key});

  @override
  State<Editor> createState() => _EditorState();
}

class _EditorState extends State<Editor> {
  final controller = TextEditingController();
  List<String> _texts = [];
  


  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void _addText(String text){
      //todo : add text
  }

  void undo(){
    //todo : undo
  }
  void _redo() {
    //todo : redo
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black87,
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
            // todo : remove all
            setState(() {
              _texts.clear();
            });
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.format_color_fill, color: Colors.black54),
            tooltip: 'Background',
            onPressed: () {
              // todo : change background
            },
          ),
          IconButton(
            icon: const Icon(Icons.undo, color: Colors.black54),
            tooltip: 'Undo',
            onPressed: () => undo(),
          ),
          IconButton(
            icon: const Icon(Icons.redo, color: Colors.black54),
            tooltip: 'Redo',
            onPressed: () => _redo(),
          ),

          PopupMenuButton<String>(
            onSelected: (value) {
              // todo : save
              if (value == 'new') {
                setState(() => _texts.clear());
              } else if (value == 'save') {
                // todo : save page
              } else if (value == 'all') {
                // todo : show all pages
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

      body: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        child: _texts.isEmpty
            ? const Center(
                child: Text(
                  "",
                  style: TextStyle(color: Colors.white54, fontSize: 20),
                ),
              )
            : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: _texts
                      .map(
                        (txt) => Container(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white10,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            txt,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
      ),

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
              showDialog(
                context: context,
                builder: (_) => TextDialog(
                  onSubmit: (text) {
                    setState(() {
                      _texts.add(text);
                    });
                  },
                ),
              );
            },
          ),
          SpeedDialChild(
            child: const Icon(Icons.brush, color: Colors.black54),
            backgroundColor: Colors.white,
            onTap: () {
              // todo: brush tool
            },
          ),
        ],
      ),

      bottomNavigationBar: Container(
        margin: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: BottomAppBar(
          color: Colors.transparent,
          elevation: 0,
          shape: const CircularNotchedRectangle(),
          notchMargin: 8,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10),
            child: EditorToolbar(
              onSize: () => print("Size pressed"),
              onStyle: () => print("Style pressed"),
              onAlign: () => print("Align pressed"),
              onHighlight: () => print("Highlight pressed"),
              onFont: () => print("Font pressed"),
              onTextColor: () => print("TextColor pressed"),
              onCopy: () => print("Copy pressed"),
              onRestore: () => print("Restore pressed"),
            ),
          ),
        ),
      ),
    );
  }
}
