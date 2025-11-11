import 'package:flutter/material.dart';
import 'ui/screens/decks_screen.dart';

void main() {
  runApp(const LeitDrawApp());
}

class LeitDrawApp extends StatelessWidget {
  const LeitDrawApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LeitDraw',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const DecksScreen(),
    );
  }
}
