import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:texteditor/models/text_item.dart';
import 'package:texteditor/widgets/alignment_conroller.dart';
import 'package:texteditor/widgets/bottom_bar.dart';
import 'package:texteditor/widgets/brush.dart';
import 'package:texteditor/widgets/color_picker.dart';
import 'package:texteditor/widgets/format_text_controllor.dart';
import 'package:texteditor/widgets/text.dart';


class Editor extends StatefulWidget {
  const Editor({super.key});

  @override
  State<Editor> createState() => _EditorState();
}

class _EditorStateSnapshot {
  final List<TextItem> texts;
  final List<BrushStroke> strokes;

  _EditorStateSnapshot({required this.texts, required this.strokes});
}

class _EditorState extends State<Editor> {
  final controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final GlobalKey _globalKey = GlobalKey();

  bool _isEraseMode = false;
  List<TextItem> _texts = [];
  List<_EditorStateSnapshot> _history = [];
  int _historyIndex = -1;
  int? _selectedTextIndex;

  final double _defaultSize = 16.0;
  final FontWeight _defaultFontWeight = FontWeight.normal;
  final TextAlign _defaultTextAlign = TextAlign.left;
  Color _defaultBackgroundColor = Colors.black87;
  final Color _defaultTextColor = Colors.white;
  final String _defaultFontFamily = 'Roboto';

  bool _isBrushMode = false;
  Color _brushColor = Colors.red;
  double _brushSize = 5.0;
  double _eraserSize = 20.0;
  List<BrushStroke> _strokes = [];
  List<Offset> _currentPoints = [];
  Offset? _dragStartPosition;
  Offset? _startTextPosition;

  bool _isHandMode = false;
  Offset? _boardOffset = Offset.zero;
  Offset? _dragStartBoard;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();

      _saveState();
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

    final textsCopy = _texts.map((t) => t.copyWith()).toList();
    final strokesCopy = _strokes
        .map(
          (s) => BrushStroke(
            points: List<Offset>.from(s.points),
            color: s.color,
            strokeWidth: s.strokeWidth,
          ),
        )
        .toList();

    _history.add(_EditorStateSnapshot(texts: textsCopy, strokes: strokesCopy));
    _historyIndex++;
    if (_history.length > 100) {
      _history.removeAt(0);
      _historyIndex--;
    }
  }

  void _addText(String text) {
    setState(() {
      _texts.add(
        TextItem(
          text: text,
          position: const Offset(50, 100),
          size: _defaultSize,
          fontWeight: _defaultFontWeight,
          textAlign: _defaultTextAlign,
          backgroundText: Colors.white.withOpacity(0.3),
          textColor: _defaultTextColor,
          fontFamily: _defaultFontFamily,
        ),
      );
      _saveState();
    });
  }

  void undo() {
    if (_historyIndex > 0) {
      setState(() {
        _historyIndex--;
        final snap = _history[_historyIndex];
        _texts = snap.texts.map((t) => t.copyWith()).toList();
        _strokes = snap.strokes
            .map(
              (s) => BrushStroke(
                points: List<Offset>.from(s.points),
                color: s.color,
                strokeWidth: s.strokeWidth,
              ),
            )
            .toList();
        _selectedTextIndex = null;
      });
    }
  }

  void _redo() {
    if (_historyIndex < _history.length - 1) {
      setState(() {
        _historyIndex++;
        final snap = _history[_historyIndex];
        _texts = snap.texts.map((t) => t.copyWith()).toList();
        _strokes = snap.strokes
            .map(
              (s) => BrushStroke(
                points: List<Offset>.from(s.points),
                color: s.color,
                strokeWidth: s.strokeWidth,
              ),
            )
            .toList();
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
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Clear board?'),
        content: const Text('This will remove all texts and drawings.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(c);
              setState(() {
                _texts.clear();
                _selectedTextIndex = null;
                _strokes.clear();
                _saveState();
              });
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Board cleared')));
            },
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  void _deleteSelected() {
    if (_selectedTextIndex != null) {
      setState(() {
        _texts.removeAt(_selectedTextIndex!);
        _selectedTextIndex = null;
        _saveState();
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Selected text deleted')));
    }
  }

  void _increaseSize() {
    if (_selectedTextIndex != null) {
      setState(() {
        double newSize = _texts[_selectedTextIndex!].size + 2;
        _texts[_selectedTextIndex!] = _texts[_selectedTextIndex!].copyWith(
          size: newSize,
        );
        _saveState();
      });
    }
  }

  void _decreaseSize() {
    if (_selectedTextIndex != null) {
      setState(() {
        double newSize = _texts[_selectedTextIndex!].size - 2;
        if (newSize < 8) newSize = 8;
        _texts[_selectedTextIndex!] = _texts[_selectedTextIndex!].copyWith(
          size: newSize,
        );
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
        _texts[_selectedTextIndex!] = _texts[_selectedTextIndex!].copyWith(
          backgroundText: newColor,
        );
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
        _texts[_selectedTextIndex!] = _texts[_selectedTextIndex!].copyWith(
          textColor: newColor,
        );
        _saveState();
      });
    }
  }

  void _toggleDecoration(TextDecoration decoration) {
    if (_selectedTextIndex == null) return;
    setState(() {
      final currentDecorations = Set<TextDecoration>.from(
        _texts[_selectedTextIndex!].decoration,
      );
      if (currentDecorations.contains(decoration)) {
        currentDecorations.remove(decoration);
      } else {
        currentDecorations.add(decoration);
      }
      _texts[_selectedTextIndex!] = _texts[_selectedTextIndex!].copyWith(
        decoration: currentDecorations,
      );
      _saveState();
    });
  }


  void _toggleBold() {
    if (_selectedTextIndex == null) return;
    setState(() {
      final currentWeight = _texts[_selectedTextIndex!].fontWeight;
      final newWeight = currentWeight == FontWeight.bold
          ? FontWeight.normal
          : FontWeight.bold;
      _texts[_selectedTextIndex!] = _texts[_selectedTextIndex!].copyWith(
        fontWeight: newWeight,
      );
      _saveState();
    });
  }

  void _toggleItalic() {
    if (_selectedTextIndex == null) return;
    setState(() {
      final currentStyle = _texts[_selectedTextIndex!].fontStyle;
      final newStyle = currentStyle == FontStyle.italic
          ? FontStyle.normal
          : FontStyle.italic;
      _texts[_selectedTextIndex!] = _texts[_selectedTextIndex!].copyWith(
        fontStyle: newStyle,
      );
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
        decoration: <TextDecoration>{},
      );
      _saveState();
    });
  }

  void _alignLeft() {
    if (_selectedTextIndex == null) return;
    setState(() {
      _texts[_selectedTextIndex!] = _texts[_selectedTextIndex!].copyWith(
        textAlign: TextAlign.left,
      );
      _saveState();
    });
  }

  void _alignCenter() {
    if (_selectedTextIndex == null) return;
    setState(() {
      _texts[_selectedTextIndex!] = _texts[_selectedTextIndex!].copyWith(
        textAlign: TextAlign.center,
      );
      _saveState();
    });
  }

  void _alignRight() {
    if (_selectedTextIndex == null) return;
    setState(() {
      _texts[_selectedTextIndex!] = _texts[_selectedTextIndex!].copyWith(
        textAlign: TextAlign.right,
      );
      _saveState();
    });
  }

  void _copySelectedText() {
    if (_selectedTextIndex == null) return;
    setState(() {
      final original = _texts[_selectedTextIndex!];
      _texts.add(
        original.copyWith(
          position: Offset(
            original.position.dx + 20,
            original.position.dy + 20,
          ),
        ),
      );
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
            "Write and Draw ",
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
                  initialColor: _defaultBackgroundColor,
                );
                if (newColor != null) {
                  setState(() {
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
            
          ],
        ),
        body: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () {
            if (!_isBrushMode) {
              setState(() => _selectedTextIndex = null);
              _focusNode.requestFocus();
            }
          },
          onPanStart: (details) {
            if(_isHandMode){
              _dragStartBoard = details.localPosition;
            }
            else if (_isBrushMode) {
              setState(() {
                _currentPoints = [details.localPosition];
                _strokes.add(
                  BrushStroke(
                    points: _currentPoints,
                    color: _isEraseMode ? _defaultBackgroundColor : _brushColor,
                    strokeWidth: _isEraseMode ? _eraserSize : _brushSize,
                  ),
                );
              });
            }
          },
          onPanUpdate: (details) {
            if (_isHandMode && _dragStartBoard != null) {
                setState(() {
                  final dx = details.localPosition.dx - _dragStartBoard!.dx;
                  final dy = details.localPosition.dy - _dragStartBoard!.dy;
                  _boardOffset = Offset(_boardOffset!.dx + dx, _boardOffset!.dy + dy);
                  _dragStartBoard = details.localPosition;
                });
            } 
            
            else if (_isBrushMode) {
              setState(() {
                _currentPoints.add(details.localPosition);
                _strokes[_strokes.length - 1] = _strokes.last.copyWith(
                  points: List.from(_currentPoints),
                  color: _isEraseMode ? _defaultBackgroundColor : _brushColor,
                  strokeWidth: _isEraseMode ? _eraserSize : _brushSize,
                );
              });
            }
          },
          onPanEnd: (_) {
            if(_isHandMode){
              _dragStartBoard = null;
            }
            else if (_isBrushMode) {
              setState(() {
                _currentPoints = [];
                _saveState();
              });
            }
          },
          child:Transform.translate(
            offset: _boardOffset!,
            key: _globalKey,
            child: Stack(
              children: [
                CustomPaint(
                  size: Size.infinite,
                  painter: BrushPainter(_strokes),
                ),

                if (_texts.isEmpty && !_isBrushMode)
                  Center(
                    child: Text(
                      'No text added yet ',
                      style: TextStyle(color: Colors.white70, fontSize: 18),
                    ),
                  ),

                if (_isBrushMode)
                  SafeArea(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: AnimatedOpacity(
                          duration: const Duration(milliseconds: 200),
                          opacity: 1,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: _isEraseMode
                                  ? Colors.blueAccent
                                  : Colors.brown,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _isEraseMode
                                      ? Icons.cleaning_services
                                      : Icons.brush,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _isEraseMode ? 'Eraser mode' : 'Brush mode',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Size: ${_isEraseMode ? _eraserSize.toInt() : _brushSize.toInt()}',
                                  style: const TextStyle(color: Colors.white70),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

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

                      onPanStart: (details) {
                        if (!_isBrushMode && _selectedTextIndex == index) {
                          _dragStartPosition = details.localPosition;
                          _startTextPosition = item.position;
                        }
                      },

                      onPanUpdate: (details) {
                        if (!_isBrushMode &&
                            _selectedTextIndex == index &&
                            _startTextPosition != null &&
                            _dragStartPosition != null) {
                          final dx =
                              details.localPosition.dx - _dragStartPosition!.dx;
                          final dy =
                              details.localPosition.dy - _dragStartPosition!.dy;

                          _updateTextPosition(
                            index,
                            Offset(
                              _startTextPosition!.dx + dx,
                              _startTextPosition!.dy + dy,
                            ),
                          );
                        }
                      },

                      onPanEnd: (_) {
                        _dragStartPosition = null;
                        _startTextPosition = null;
                      },

                      onDoubleTap: () {
                        if (!_isBrushMode) {
                          showDialog(
                            context: context,
                            builder: (_) => TextDialog(
                              initialText: item.text,
                              onSubmit: (newText) {
                                setState(() {
                                  _texts[index] = _texts[index].copyWith(
                                    text: newText,
                                    fontStyle: _texts[index].fontStyle,
                                  );
                                  _saveState();
                                });
                              },
                            ),
                          );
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
                            decoration: TextDecoration.combine(
                              item.decoration.toList(),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ],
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
                  builder: (_) =>
                      TextDialog(onSubmit: (text) => _addText(text)),
                );
              },
            ),
            SpeedDialChild(
              child: const Icon(Icons.brush, color: Colors.black54),
              backgroundColor: Colors.white,
              onTap: () {
                setState(() {
                  _isBrushMode = !_isBrushMode;
                  if (!_isBrushMode) _isEraseMode = false;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      _isBrushMode
                          ? 'Brush mode enabled'
                          : 'Brush mode disabled',
                    ),
                  ),
                );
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 20.0,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    EditorToolbar(
                      onIncreaseSize: _increaseSize,
                      onDecreaseSize: _decreaseSize,
                      currentSize: _selectedTextIndex != null
                          ? _texts[_selectedTextIndex!].size
                          : _defaultSize,
                    ),
                    const SizedBox(width: 20),
                    FormatTextController(
                      onBold: _toggleBold,
                      onItalic: _toggleItalic,
                      onUnderline: _toggleUnderline,
                      onStrike: _toggleStrike,
                      onNormal: _setNormalFormat,
                    ),
                    const SizedBox(width: 20),
                    AlignmentController(
                      onLeft: _alignLeft,
                      onCenter: _alignCenter,
                      onRight: _alignRight,
                    ),
                    const SizedBox(width: 20),
                    IconButton(
                      tooltip: "Highlight",
                      icon: const Icon(Icons.format_color_fill),
                      onPressed: _changeHighlight,
                    ),
                    IconButton(
                      tooltip: "Text Color",
                      icon: const Icon(Icons.format_color_text),
                      onPressed: _changeTextColor,
                    ),
                    IconButton(
                      tooltip: "Copy",
                      icon: const Icon(Icons.copy),
                      onPressed: _copySelectedText,
                    ),

                    IconButton(
                      tooltip: "Brush Color",
                      icon: const Icon(Icons.color_lens),
                      onPressed: () async {
                        final newColor = await showAppColorPicker(
                          context,
                          initialColor: _brushColor,
                        );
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

                    IconButton(
                      tooltip: "Eraser",
                      icon: Icon(
                        Icons.backspace,
                        color: _isEraseMode ? Colors.blue : Colors.black54,
                      ),
                      onPressed: () {
                        setState(() {
                          _isBrushMode = true;
                          _isEraseMode = !_isEraseMode;
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              _isEraseMode
                                  ? 'Eraser enabled'
                                  : 'Eraser disabled',
                            ),
                          ),
                        );
                      },
                    ),

                    IconButton(
                      tooltip: "Increase Eraser Size",
                      icon: const Icon(Icons.add),
                      onPressed: () {
                        setState(() {
                          _eraserSize += 2;
                          if (_eraserSize > 200) _eraserSize = 200;
                        });
                      },
                    ),
                    IconButton(
                      tooltip: "Decrease Eraser Size",
                      icon: const Icon(Icons.remove),
                      onPressed: () {
                        setState(() {
                          _eraserSize -= 2;
                          if (_eraserSize < 2) _eraserSize = 2;
                        });
                      },
                    ),
                    IconButton(
                      tooltip: "move",
                      icon: const Icon(Icons.pan_tool),
                      onPressed :(){
                        setState(() {
                            _isHandMode = !_isHandMode;
                            _isBrushMode = false;
                            _isEraseMode = false;
                            _selectedTextIndex = null;
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(_isHandMode ? 'Hand mode enabled' : 'Hand mode disabled')),
                          );
                      }
                      )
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
