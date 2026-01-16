import 'package:flutter/material.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sistem Beasiswa Microservice',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      // Kita langsung ke Login dulu
      home: const LoginScreen(),
    );
  }
}
