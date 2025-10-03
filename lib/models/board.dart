import 'package:flutter/material.dart';
import 'package:texteditor/models/text_item.dart';
import 'package:texteditor/widgets/brush.dart';
/*
class BoardData {
  final List<TextItem> texts;
  final List<BrushStroke> strokes;
  final Color backgroundColor;
  final DateTime savedAt;

  BoardData({
    required this.texts,
    required this.strokes,
    required this.backgroundColor,
    required this.savedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'texts': texts.map((t) => t.toJson()).toList(),
      'strokes': strokes.map((s) => s.toJson()).toList(),
      'backgroundColor': backgroundColor.value,
      'savedAt': savedAt.toIso8601String(),
    };
  }

  factory BoardData.fromJson(Map<String, dynamic> json) {
    return BoardData(
      texts: (json['texts'] as List)
          .map((t) => TextItem.fromJson(t as Map<String, dynamic>))
          .toList(),
      strokes: (json['strokes'] as List)
          //.map((s) => BrushStroke.fromJson(s as Map<String, dynamic>))
          .toList(),
      backgroundColor: Color(json['backgroundColor'] as int),
      savedAt: DateTime.parse(json['savedAt'] as String),
    );
  }
}*/