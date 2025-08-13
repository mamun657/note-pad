import 'package:flutter/material.dart';
import 'screen/node_screen.dart'; // ✅ Correct import

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Notes App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blueGrey,
        scaffoldBackgroundColor: const Color(0xFF1E1E1E), // ✅ Fixed
      ),
      home: const NotesScreen(), // ✅ Must match class name in node_screen.dart
    );
  }
}
