import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:texteditor/widgets/alignment_conroller.dart';
import 'package:texteditor/widgets/bottom_bar.dart';
import 'package:texteditor/widgets/brush.dart';
import 'package:texteditor/widgets/color_picker.dart';
import 'package:texteditor/widgets/format_text_controllor.dart';
import 'package:texteditor/widgets/text.dart';
import 'package:texteditor/widgets/text_item.dart';

class Editor extends StatefulWidget {
  const Editor({super.key});

  @override
  State<Editor> createState() => _EditorState();
}

class _EditorState extends State<Editor> {
  final controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _isEraseMode = false;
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

  // 🎨 Brush state
  bool _isBrushMode = false;
  Color _brushColor = Colors.red;
  double _brushSize = 5.0;
  List<BrushStroke> _strokes = [];
  List<Offset> _currentPoints = [];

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
    _history.add(_texts.map((item) => item.copyWith(fontStyle: FontStyle.normal)).toList());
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
        _texts = _history[_historyIndex].map((item) => item.copyWith(fontStyle: FontStyle.normal)).toList();
        _selectedTextIndex = null;
      });
    }
  }

  void _redo() {
    if (_historyIndex < _history.length - 1) {
      setState(() {
        _historyIndex++;
        _texts = _history[_historyIndex].map((item) => item.copyWith(fontStyle: FontStyle.normal)).toList();
        _selectedTextIndex = null;
      });
    }
  }

  void _updateTextPosition(int index, Offset newPosition) {
    setState(() {
      _texts[index] = _texts[index].copyWith(fontStyle: FontStyle.normal, position: newPosition);
    });
  }

  void _removeAll() {
    setState(() {
      _texts.clear();
      _selectedTextIndex = null;
      _strokes.clear(); 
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

  void _increaseSize() {
    if (_selectedTextIndex != null) {
      setState(() {
        double newSize = _texts[_selectedTextIndex!].size + 2;
        _texts[_selectedTextIndex!] =
            _texts[_selectedTextIndex!].copyWith(size: newSize, fontStyle: FontStyle.normal);
        _saveState();
      });
    }
  }

  void _decreaseSize() {
    if (_selectedTextIndex != null) {
      setState(() {
        double newSize = _texts[_selectedTextIndex!].size - 2;
        if (newSize < 8) newSize = 8;
        _texts[_selectedTextIndex!] =
            _texts[_selectedTextIndex!].copyWith(size: newSize, fontStyle: FontStyle.normal);
        _saveState();
      });
    }
  }

  void _changeHighlight() async {
    if (_selectedTextIndex == null) return;
    final newColor = await showAppColorPicker(context, initialColor: _texts[_selectedTextIndex!].backgroundText);
    if (newColor != null) {
      setState(() {
        _texts[_selectedTextIndex!] =
            _texts[_selectedTextIndex!].copyWith(fontStyle: FontStyle.normal, backgroundText: newColor);
        _saveState();
      });
    }
  }

  void _changeTextColor() async {
    if (_selectedTextIndex == null) return;
    final newColor = await showAppColorPicker(context, initialColor: _texts[_selectedTextIndex!].textColor);
    if (newColor != null) {
      setState(() {
        _texts[_selectedTextIndex!] =
            _texts[_selectedTextIndex!].copyWith(fontStyle: FontStyle.normal, textColor: newColor);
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
      _texts[_selectedTextIndex!] =
          _texts[_selectedTextIndex!].copyWith(fontStyle: FontStyle.normal, decoration: currentDecorations);
      _saveState();
    });
  }

  void _toggleBold() {
    if (_selectedTextIndex == null) return;
    setState(() {
      final currentWeight = _texts[_selectedTextIndex!].fontWeight;
      final newWeight = currentWeight == FontWeight.bold ? FontWeight.normal : FontWeight.bold;
      _texts[_selectedTextIndex!] =
          _texts[_selectedTextIndex!].copyWith(fontStyle: FontStyle.normal, fontWeight: newWeight);
      _saveState();
    });
  }

  void _toggleItalic() {
    if (_selectedTextIndex == null) return;
    setState(() {
      final currentStyle = _texts[_selectedTextIndex!].fontStyle;
      final newStyle = currentStyle == FontStyle.italic ? FontStyle.normal : FontStyle.italic;
      _texts[_selectedTextIndex!] = _texts[_selectedTextIndex!].copyWith(fontStyle: newStyle);
      _saveState();
    });
  }

  void _toggleUnderline() => _toggleDecoration(TextDecoration.underline);
  void _toggleStrike() => _toggleDecoration(TextDecoration.lineThrough);

  void _setNormalFormat() {
    if (_selectedTextIndex == null) return;
    setState(() {
      _texts[_selectedTextIndex!] = _texts[_selectedTextIndex!].copyWith(
        fontStyle: FontStyle.normal,
        fontWeight: FontWeight.normal,
        decoration: const <TextDecoration>{},
      );
      _saveState();
    });
  }

  void _alignLeft() {
    if (_selectedTextIndex == null) return;
    setState(() {
      _texts[_selectedTextIndex!] =
          _texts[_selectedTextIndex!].copyWith(fontStyle: FontStyle.normal, textAlign: TextAlign.left);
      _saveState();
    });
  }

  void _alignCenter() {
    if (_selectedTextIndex == null) return;
    setState(() {
      _texts[_selectedTextIndex!] =
          _texts[_selectedTextIndex!].copyWith(fontStyle: FontStyle.normal, textAlign: TextAlign.center);
      _saveState();
    });
  }

  void _alignRight() {
    if (_selectedTextIndex == null) return;
    setState(() {
      _texts[_selectedTextIndex!] =
          _texts[_selectedTextIndex!].copyWith(fontStyle: FontStyle.normal, textAlign: TextAlign.right);
      _saveState();
    });
  }

  void _copySelectedText() {
    if (_selectedTextIndex == null) return;
    setState(() {
      final original = _texts[_selectedTextIndex!];
      _texts.add(original.copyWith(
        fontStyle: FontStyle.normal,
        position: Offset(original.position.dx + 20, original.position.dy + 20),
      ));
      _saveState();
    });
  }

  // ---------------- WIDGET ----------------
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
          title: const Text("Text Editor", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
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
                final newColor = await showAppColorPicker(context, initialColor: _defaultBackgroundColor);
                if (newColor != null) {
                  setState(() {
                    _defaultBackgroundColor = newColor;
                  });
                }
              },
            ),
            IconButton(icon: const Icon(Icons.undo, color: Colors.black54), tooltip: 'Undo', onPressed: undo),
            IconButton(icon: const Icon(Icons.redo, color: Colors.black54), tooltip: 'Redo', onPressed: _redo),
            PopupMenuButton<String>(
              onSelected: (value){
                if(value =="new"){

                }
                else if(value =="save"){
                  
                }
                else if(value =="all pages"){

                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: "new",
                  child: Text("New"),
                ),
                const PopupMenuItem(
                  value: "save",
                  child: Text("Save"),
                ),
                const PopupMenuItem(
                  value: "all pages",
                  child: Text("All pages"),
                ),
              ],
            )
          ],
        ),
        body: GestureDetector(
          onTap: () {
            if (!_isBrushMode) {
              setState(() => _selectedTextIndex = null);
              _focusNode.requestFocus();
            }
          },
        onPanStart: (details) {
  if (_isBrushMode) {
    setState(() {
      _currentPoints = [details.localPosition];
      _strokes.add(
        BrushStroke(
          points: _currentPoints,
          color: _isEraseMode ? _defaultBackgroundColor : _brushColor,
          strokeWidth: _brushSize,
        ),
      );
    });
  }
},
onPanUpdate: (details) {
  if (_isBrushMode) {
    setState(() {
      _currentPoints.add(details.localPosition);
      _strokes[_strokes.length - 1] = _strokes.last.copyWith(
        points: List.from(_currentPoints),
        color: _isEraseMode ? _defaultBackgroundColor : _brushColor,
      );
    });
  }
},

          onPanEnd: (_) {
            if (_isBrushMode) {
              setState(() {
                _currentPoints = [];
              });
            }
          },
          child: Stack(
            children: [
              CustomPaint(size: Size.infinite, painter: BrushPainter(_strokes)),

              
              ..._texts.asMap().entries.map((entry) {
                int index = entry.key;
                TextItem item = entry.value;
                bool isSelected = _selectedTextIndex == index;

                return Positioned(
                  left: item.position.dx,
                  top: item.position.dy,
                  child: GestureDetector(
                    onTap: () {
                      if (!_isBrushMode) {
                        setState(() => _selectedTextIndex = index);
                        _focusNode.requestFocus();
                      }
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
                          fontStyle: item.fontStyle,
                          decoration: TextDecoration.combine(item.decoration.toList()),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ],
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
                  builder: (_) => TextDialog(onSubmit: (text) => _addText(text)),
                );
              },
            ),
            SpeedDialChild(
              child: const Icon(Icons.brush, color: Colors.black54),
              backgroundColor: Colors.white,
              onTap: () {
                setState(() {
                  _isBrushMode = !_isBrushMode;
                });
              },
            ),
          ],
        ),
        bottomNavigationBar: Container(
          margin: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 4))],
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
                child: Row(
                  children: [
                    EditorToolbar(
                        onIncreaseSize: _increaseSize,
                        onDecreaseSize: _decreaseSize,
                        currentSize: _selectedTextIndex != null ? _texts[_selectedTextIndex!].size : _defaultSize),
                    const SizedBox(width: 20),
                    FormatTextController(
                      onBold: _toggleBold,
                      onItalic: _toggleItalic,
                      onUnderline: _toggleUnderline,
                      onStrike: _toggleStrike,
                      onNormal: _setNormalFormat,
                    ),
                    const SizedBox(width: 20),
                    AlignmentController(onLeft: _alignLeft, onCenter: _alignCenter, onRight: _alignRight),
                    const SizedBox(width: 20),
                    IconButton(tooltip: "Highlight", icon: const Icon(Icons.format_color_fill), onPressed: _changeHighlight),
                    IconButton(tooltip: "Text Color", icon: const Icon(Icons.format_color_text), onPressed: _changeTextColor),
                    IconButton(tooltip: "Copy", icon: const Icon(Icons.copy), onPressed: _copySelectedText),

                    // Brush Controls
                    IconButton(
                      tooltip: "Brush Color",
                      icon: const Icon(Icons.color_lens),
                      onPressed: () async {
                        final newColor = await showAppColorPicker(context, initialColor: _brushColor);
                        if (newColor != null) {
                          setState(() => _brushColor = newColor);
                        }
                      },
                    ),
                    IconButton(
                      tooltip: "Increase Brush Size",
                      icon: const Icon(Icons.add_circle),
                      onPressed: () {
                        setState(() {
                          _brushSize += 2;
                          if (_brushSize > 50) _brushSize = 50;
                        });
                      },
                    ),
                    IconButton(
                      tooltip: "Decrease Brush Size",
                      icon: const Icon(Icons.remove_circle),
                      onPressed: () {
                        setState(() {
                          _brushSize -= 2;
                          if (_brushSize < 2) _brushSize = 2;
                        });
                      },
                    ),

                    //eraser 
                    IconButton(
                        tooltip: "Eraser",
                        icon: Icon(
                          Icons.backspace,
                          color: _isEraseMode ? Colors.blue : Colors.black54, // يتلون لو شغال
                        ),
                        onPressed: () {
                          setState(() {
                            _isBrushMode = true;     // ندخل وضع الرسم
                            _isEraseMode = !_isEraseMode; // نبدل وضع الممحاة
                          });
                        },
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
