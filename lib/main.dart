import 'package:flutter/material.dart';
import 'package:texteditor/screens/splash_screen.dart';

void main(){
    runApp(TextEditor());
}
class TextEditor extends StatelessWidget {
  const TextEditor({super.key});

  @override

  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home : SplashScreen(),
    );
  }
}
