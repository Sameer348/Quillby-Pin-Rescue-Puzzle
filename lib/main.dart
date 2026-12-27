import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'home/home_screen.dart';
import 'legal.dart';
import 'save.dart';
import 'sound.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final save = Save(await SharedPreferences.getInstance());
  final sound = Sound(save);
  runApp(QuillbyApp(save: save, sound: sound));
  await sound.init();
}

class QuillbyApp extends StatelessWidget {
  const QuillbyApp({super.key, required this.save, this.sound});
  final Save save;
  final Sound? sound;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: appTitle,
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFD9A336), brightness: Brightness.dark, surface: const Color(0xFF26140F)),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: const Size(160, 52), backgroundColor: const Color(0xFF3B7340), foregroundColor: Colors.white),
      ),
    ),
    home: HomeScreen(save: save, sound: sound),
  );
}
