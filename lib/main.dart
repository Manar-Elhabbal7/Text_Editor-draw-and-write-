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
/*
  //first : undo and redo not work for brush ,
  second :eraser not work on default,
  third : allow saving for the board 
  //fourth : allow change eraser size 
  //fifth : show banner for the mode 
  //sixth : show snackbars for each state
  //sivnth : write like no text when open 
 */