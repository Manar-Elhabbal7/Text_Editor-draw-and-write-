
import 'package:flutter/material.dart';

class TextItem {
  String text;
  Offset position;
  double size;
  FontWeight fontWeight;
  TextAlign textAlign;
  Color backgroundText;
  Color textColor;
  String fontFamily;
  Set<TextDecoration> decoration;
  FontStyle fontStyle;

  TextItem({
    required this.text,
    required this.position,
    this.size = 16.0,
    this.fontWeight = FontWeight.normal,
    this.textAlign = TextAlign.left,
    this.backgroundText = Colors.transparent,
    this.textColor = Colors.black,
    this.fontFamily = 'Roboto',
    this.decoration = const {},
    this.fontStyle = FontStyle.normal,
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
    FontStyle? fontStyle,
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
      fontStyle: fontStyle ?? this.fontStyle,
    );
  }


  Map<String, dynamic> toJson() {
  return {
    'text': text,
    'position': {'dx': position.dx, 'dy': position.dy},
    'size': size,
    'fontWeight': fontWeight.index,
    'textAlign': textAlign.index,
    'backgroundText': backgroundText.value,
    'textColor': textColor.value,
    'fontFamily': fontFamily,
    'fontStyle': fontStyle.index,
    'decoration': decoration.map((d) => d.toString()).toList(),
  };
}

factory TextItem.fromJson(Map<String, dynamic> json) {
  return TextItem(
    text: json['text'],
    position: Offset(json['position']['dx'], json['position']['dy']),
    size: json['size'],
    fontWeight: FontWeight.values[json['fontWeight']],
    textAlign: TextAlign.values[json['textAlign']],
    backgroundText: Color(json['backgroundText']),
    textColor: Color(json['textColor']),
    fontFamily: json['fontFamily'],
    fontStyle: FontStyle.values[json['fontStyle']],
    decoration: (json['decoration'] as List)
        .map((d) => d == 'TextDecoration.underline' 
            ? TextDecoration.underline 
            : TextDecoration.lineThrough)
        .toSet(),
  );
}
}
