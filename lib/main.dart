import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const VoiceMemoApp());
}

class VoiceMemoApp extends StatelessWidget {
  const VoiceMemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '语音速记',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.dark(
          primary: Color(0xFF6366f1),
          secondary: Color(0xFF8b5cf6),
          surface: Color(0xFF1a1a2e),
        ),
        scaffoldBackgroundColor: Color(0xFF1a1a2e),
        fontFamily: null, // 使用系统默认字体，中文友好
      ),
      home: HomeScreen(),
    );
  }
}
