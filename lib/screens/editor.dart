import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:texteditor/widgets/alignment_conroller.dart';
import 'package:texteditor/widgets/bottom_bar.dart';
import 'package:texteditor/widgets/color_picker.dart';
import 'package:texteditor/widgets/format_text_controllor.dart';
import 'package:texteditor/widgets/text.dart';

class TextItem {
  String text;
  Offset position;
  double size;
  FontWeight fontWeight;
  TextAlign textAlign;
  Color backgroundText;
  Color textColor;
  String fontFamily;
  Set<TextDecoration> decoration; // Added for underline and strikethrough
  
  TextItem({
    required this.text,
    required this.position,
    this.size = 16.0,
    this.fontWeight = FontWeight.normal,
    this.textAlign = TextAlign.left,
    this.backgroundText = Colors.transparent,
    this.textColor = Colors.white,
    this.fontFamily = 'Roboto',
    this.decoration = const <TextDecoration>{}, // Initialize decoration
  });
  
  TextItem copyWith({
    String? text,
    Offset? position,
    double? size,
    FontWeight? fontWeight,
    TextAlign? textAlign,
    Color? backgroundText,
    Color? textColor,
    String? fontFamily,
    Set<TextDecoration>? decoration,
  }) {
    return TextItem(
      text: text ?? this.text,
      position: position ?? this.position,
      size: size ?? this.size,
      fontWeight: fontWeight ?? this.fontWeight,
      textAlign: textAlign ?? this.textAlign,
      backgroundText: backgroundText ?? this.backgroundText,
      textColor: textColor ?? this.textColor,
      fontFamily: fontFamily ?? this.fontFamily,
      decoration: decoration ?? this.decoration,
    );
  }
}

class Editor extends StatefulWidget {
  const Editor({super.key});

  @override
  State<Editor> createState() => _EditorState();
}

class _EditorState extends State<Editor> {
  final controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  List<TextItem> _texts = [];
  List<List<TextItem>> _history = [];
  int _historyIndex = -1;
  int? _selectedTextIndex;
  
  double _defaultSize = 16.0;
  FontWeight _defaultFontWeight = FontWeight.normal;
  TextAlign _defaultTextAlign = TextAlign.left;
  Color _defaultBackgroundColor = Colors.black87;
  Color _defaultTextColor = Colors.white;
  String _defaultFontFamily = 'Roboto';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _saveState() {
    if (_historyIndex < _history.length - 1) {
      _history = _history.sublist(0, _historyIndex + 1);
    }
    
    _history.add(_texts.map((item) => item.copyWith()).toList());
    _historyIndex++;
    
    if (_history.length > 50) {
      _history.removeAt(0);
      _historyIndex--;
    }
  }

  void _addText(String text) {
    setState(() {
      _texts.add(TextItem(
        text: text,
        position: const Offset(50, 100),
        size: _defaultSize,
        fontWeight: _defaultFontWeight,
        textAlign: _defaultTextAlign,
        backgroundText: Colors.white.withOpacity(0.3),
        textColor: _defaultTextColor,
        fontFamily: _defaultFontFamily,
      ));
      _saveState();
    });
  }

  void undo() {
    if (_historyIndex > 0) {
      setState(() {
        _historyIndex--;
        _texts = _history[_historyIndex].map((item) => item.copyWith()).toList();
        _selectedTextIndex = null;
      });
    }
  }

  void _redo() {
    if (_historyIndex < _history.length - 1) {
      setState(() {
        _historyIndex++;
        _texts = _history[_historyIndex].map((item) => item.copyWith()).toList();
        _selectedTextIndex = null;
      });
    }
  }

  void _updateTextPosition(int index, Offset newPosition) {
    setState(() {
      _texts[index] = _texts[index].copyWith(position: newPosition);
    });
  }

  void _removeAll() {
    setState(() {
      _texts.clear();
      _selectedTextIndex = null;
      _saveState();
    });
  }

  void _deleteSelected() {
    if (_selectedTextIndex != null) {
      setState(() {
        _texts.removeAt(_selectedTextIndex!);
        _selectedTextIndex = null;
        _saveState();
      });
    }
  }

  // Toolbar Functions
  void _increaseSize() {
    if (_selectedTextIndex != null) {
      setState(() {
        double newSize = _texts[_selectedTextIndex!].size + 2;
        _texts[_selectedTextIndex!] =
            _texts[_selectedTextIndex!].copyWith(size: newSize);
        _saveState();
      });
    }
  }

  void _decreaseSize() {
    if (_selectedTextIndex != null) {
      setState(() {
        double newSize = _texts[_selectedTextIndex!].size - 2;
        if (newSize < 8) newSize = 8; // minimum size
        _texts[_selectedTextIndex!] =
            _texts[_selectedTextIndex!].copyWith(size: newSize);
        _saveState();
      });
    }
  }


  void _changeHighlight() async {
    if (_selectedTextIndex == null) return;
    
    final newColor = await showAppColorPicker(
      context,
      initialColor: _texts[_selectedTextIndex!].backgroundText,
    );
    
    if (newColor != null) {
      setState(() {
        _texts[_selectedTextIndex!] = _texts[_selectedTextIndex!]
            .copyWith(backgroundText: newColor);
        _saveState();
      });
    }
  }

  void _changeTextColor() async {
    if (_selectedTextIndex == null) return;
    
    final newColor = await showAppColorPicker(
      context,
      initialColor: _texts[_selectedTextIndex!].textColor,
    );
    
    if (newColor != null) {
      setState(() {
        _texts[_selectedTextIndex!] = _texts[_selectedTextIndex!]
            .copyWith(textColor: newColor);
        _saveState();
      });
    }
  }
  
  void _toggleDecoration(TextDecoration decoration) {
    if (_selectedTextIndex == null) return;
    setState(() {
      final currentDecorations = Set<TextDecoration>.from(_texts[_selectedTextIndex!].decoration);
      
      if (currentDecorations.contains(decoration)) {
        currentDecorations.remove(decoration);
      } else {
        currentDecorations.add(decoration);
      }
      
      _texts[_selectedTextIndex!] = _texts[_selectedTextIndex!]
          .copyWith(decoration: currentDecorations);
      _saveState();
    });
  }
  
  void _toggleBold() {
    if (_selectedTextIndex == null) return;
    setState(() {
      final currentWeight = _texts[_selectedTextIndex!].fontWeight;
      final newWeight = currentWeight == FontWeight.bold ? FontWeight.normal : FontWeight.bold;
      _texts[_selectedTextIndex!] = _texts[_selectedTextIndex!]
          .copyWith(fontWeight: newWeight);
      _saveState();
    });
  }

  void _toggleItalic() {
    // Note: Flutter doesn't have a direct 'italic' FontWeight.
    // We typically use FontStyle.italic, but TextItem only stores FontWeight.
    // To support this, TextItem would need a FontStyle property.
    // For now, this serves as a placeholder.
    print('Italic toggle needs FontStyle in TextItem');
  }

  void _toggleUnderline() {
    _toggleDecoration(TextDecoration.underline);
  }

  void _toggleStrike() {
    _toggleDecoration(TextDecoration.lineThrough);
  }

  void _setNormalFormat() {
    if (_selectedTextIndex == null) return;
    setState(() {
      _texts[_selectedTextIndex!] = _texts[_selectedTextIndex!].copyWith(
        fontWeight: FontWeight.normal,
        decoration: const <TextDecoration>{},
      );
      _saveState();
    });
  }
  

  void _copySelectedText() {
    if (_selectedTextIndex == null) return;
    
    setState(() {
      final original = _texts[_selectedTextIndex!];
      _texts.add(original.copyWith(
        position: Offset(original.position.dx + 20, original.position.dy + 20),
      ));
      _saveState();
    });
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: (KeyEvent event) {
        if (event is KeyDownEvent) {
          if (event.logicalKey == LogicalKeyboardKey.backspace ||
              event.logicalKey == LogicalKeyboardKey.delete) {
            if (_selectedTextIndex != null) {
              _deleteSelected();
            }
          }
        }
      },
      child: Scaffold(
        backgroundColor: _defaultBackgroundColor,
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
            onPressed: _removeAll,
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.format_color_fill, color: Colors.black54),
              tooltip: 'Background',
              onPressed: () async {
                final newColor = await showAppColorPicker(
                  context,
                  initialColor: _defaultBackgroundColor
                );
                if(newColor != null){
                  setState((){
                      _defaultBackgroundColor = newColor;
                  });
                }
              },
            ),
            IconButton(
              icon: const Icon(Icons.undo, color: Colors.black54),
              tooltip: 'Undo',
              onPressed: undo,
            ),
            IconButton(
              icon: const Icon(Icons.redo, color: Colors.black54),
              tooltip: 'Redo',
              onPressed: _redo,
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'new') {
                  _removeAll();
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
        body: GestureDetector(
          onTap: () {
            setState(() => _selectedTextIndex = null);
            _focusNode.requestFocus();
          },
          child: Container(
            width: double.infinity,
            height: double.infinity,
            padding: const EdgeInsets.all(16),
            child: _texts.isEmpty
                ? const Center(
                    child: Text(
                      "Add text to start editing",
                      style: TextStyle(color: Colors.white54, fontSize: 20),
                    ),
                  )
                : Stack(
                    children: _texts.asMap().entries.map((entry) {
                      int index = entry.key;
                      TextItem item = entry.value;
                      bool isSelected = _selectedTextIndex == index;
                      
                      return Positioned(
                        left: item.position.dx,
                        top: item.position.dy,
                        child: GestureDetector(
                          onTap: () {
                            setState(() => _selectedTextIndex = index);
                            _focusNode.requestFocus();
                          },
                          onDoubleTap: () {
                            showDialog(
                              context: context,
                              builder: (_) => TextDialog(
                                initialText: item.text,
                                onSubmit: (newText) {
                                  setState(() {
                                    _texts[index] = _texts[index].copyWith(text: newText);
                                    _saveState();
                                  });
                                },
                              ),
                            );
                          },
                          child: Draggable(
                            feedback: Material(
                              color: Colors.transparent,
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: item.backgroundText.withOpacity(0.7),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  item.text,
                                  textAlign: item.textAlign,
                                  style: TextStyle(
                                    color: item.textColor.withOpacity(0.7),
                                    fontSize: item.size,
                                    fontWeight: item.fontWeight,
                                    fontFamily: item.fontFamily,
                                    decoration: TextDecoration.combine(item.decoration.toList()),
                                  ),
                                ),
                              ),
                            ),
                            childWhenDragging: Opacity(
                              opacity: 0.3,
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: item.backgroundText,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  item.text,
                                  textAlign: item.textAlign,
                                  style: TextStyle(
                                    color: item.textColor,
                                    fontSize: item.size,
                                    fontWeight: item.fontWeight,
                                    fontFamily: item.fontFamily,
                                    decoration: TextDecoration.combine(item.decoration.toList()),
                                  ),
                                ),
                              ),
                            ),
                            onDragEnd: (details) {
                              _updateTextPosition(index, details.offset);
                              _saveState();
                            },
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: item.backgroundText,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isSelected ? Colors.blue : Colors.white24,
                                  width: isSelected ? 2 : 1,
                                ),
                              ),
                              child: Text(
                                item.text,
                                textAlign: item.textAlign,
                                style: TextStyle(
                                  color: item.textColor,
                                  fontSize: item.size,
                                  fontWeight: item.fontWeight,
                                  fontFamily: item.fontFamily,
                                  decoration: TextDecoration.combine(item.decoration.toList()),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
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
                      _addText(text);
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
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),

            child: BottomAppBar(
              color: Colors.transparent,
              elevation: 0,
              shape: const CircularNotchedRectangle(),
              notchMargin: 8,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10),
                child :Row( // Use Row to place format controller and toolbar side-by-side
                  children: [
                    FormatTextController(
                      onBold: _toggleBold,
                      onItalic: _toggleItalic,
                      onUnderline: _toggleUnderline,
                      onStrike: _toggleStrike,
                      onNormal: _setNormalFormat,
                    ),

                    const SizedBox(width: 20),

                    EditorToolbar(
                        onIncreaseSize: _increaseSize,
                        onDecreaseSize: _decreaseSize,
                        currentSize: _selectedTextIndex != null
                            ? _texts[_selectedTextIndex!].size
                            : _defaultSize,
                        
                        
                        onAlign: () {
                          AlignmentController(
                          currentAlign: _selectedTextIndex != null
                              ? _texts[_selectedTextIndex!].textAlign
                              : _defaultTextAlign,
                          onAlign: (align) {
                            if (_selectedTextIndex != null) {
                              setState(() {
                                _texts[_selectedTextIndex!] =
                                    _texts[_selectedTextIndex!].copyWith(textAlign: align);
                              });
                            }
                          },
                        );
                        },
                        onHighlight: _changeHighlight,
                        onTextColor: _changeTextColor,
                        onCopy: _copySelectedText,
                        onRestore: () {
                          setState(() {
                            _defaultBackgroundColor = Colors.black87;
                          });
                        },
                        formatTextController: FormatTextController(onBold: _toggleBold, onItalic: _toggleItalic, onUnderline: _toggleUnderline, onStrike: _toggleStrike, onNormal: _setNormalFormat),
                      ),
                  ],
                ),
            
              ),
            ),
          ),
        ),
      ),
    );
  }
}