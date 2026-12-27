import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'game/play_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const QuillbyApp());
}

class QuillbyApp extends StatelessWidget {
  const QuillbyApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Quillby',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFD9A336), brightness: Brightness.dark, surface: const Color(0xFF26140F)),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: const Size(160, 52), backgroundColor: const Color(0xFF3B7340), foregroundColor: Colors.white),
      ),
    ),
    home: PlayScreen(index: 0, onWon: (_, _) {}),
  );
}
