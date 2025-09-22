import 'package:flutter/material.dart';
import 'screens/main_screen.dart';

void main() {
  runApp(const FootMonitorApp());
}

class FootMonitorApp extends StatelessWidget {
  const FootMonitorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Foot Health Monitor',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const MainScreen(),
    );
  }
}
