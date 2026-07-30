import 'package:flutter/material.dart';
import 'splash_screen.dart';

void main() {
  runApp(const SocietyManagementApp());
}

class SocietyManagementApp extends StatelessWidget {
  const SocietyManagementApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Surya Apartment',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue, scaffoldBackgroundColor: Colors.white),
      home: const SplashScreen(),
    );
  }
}