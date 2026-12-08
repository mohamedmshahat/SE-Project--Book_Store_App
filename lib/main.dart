import 'package:flutter/material.dart';
import 'services/app_theme.dart';
import 'view/home.dart';

void main() {
  theme:
  AppTheme();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: Home());
  }
}
