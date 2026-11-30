import 'package:flutter/material.dart';
import 'LoginPage.dart';

class AppColors {
  static const dark = Color(0xFF3E2723);
  static const brown = Color(0xFF8D5F3C);
  static const cream = Color(0xFFF7EDE0);
  static const field = Color(0xFFFFF6EA);
  static const border = Color(0xFFE8D5B5);
  static const chip = Color(0xFFEBD6B8);
}

void main() => runApp(const MewchApp());

class MewchApp extends StatelessWidget {
  const MewchApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Mewch Cat Cafe',
        theme: ThemeData(fontFamily: 'Inter', useMaterial3: true),
        home: const LoginPage(),
      );
}