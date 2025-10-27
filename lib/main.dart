import 'package:flutter/material.dart';
import 'package:wifi_hotspot_package_manager/Core/theme/app_theme.dart';
import 'package:wifi_hotspot_package_manager/Features/Login%20Screen/presentation/auth_gate.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Package Manager App',
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: ThemeMode.system,
      home: const AuthGate(),
      debugShowCheckedModeBanner: false,
    );
  }
}
