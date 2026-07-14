import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(MagicBgStudioApp());
}

class MagicBgStudioApp extends StatelessWidget {
  const MagicBgStudioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BG Magic Pro',
      theme: ThemeData.light().copyWith(
        scaffoldBackgroundColor: Colors.white,
        colorScheme: const ColorScheme.light(
          primary: Color(0xFFE35336),
          secondary: Color(0xFFFF7052),
        ),
      ),
      home: const SplashScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
