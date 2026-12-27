import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'home/home_screen.dart';
import 'save.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(QuillbyApp(save: Save(await SharedPreferences.getInstance())));
}

class QuillbyApp extends StatelessWidget {
  const QuillbyApp({super.key, required this.save});
  final Save save;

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
    home: HomeScreen(save: save),
  );
}
