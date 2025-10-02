import 'dart:ui';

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
    this.textColor = Colors.white,
    this.fontFamily = 'Roboto',
    this.decoration = const <TextDecoration>{},
    this.fontStyle = FontStyle.normal
    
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
    Set<TextDecoration>? decoration, required FontStyle fontStyle,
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