import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'dashboard_screen.dart';
import 'owner_dashboard_screen.dart';
import 'api_service.dart';
import 'auth_storage.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final startScreenFuture = _resolveStartScreen();
    await Future.delayed(const Duration(seconds: 2));
    final startScreen = await startScreenFuture;

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => startScreen),
    );
  }

  // Validates any stored session token and routes straight to the right
  // dashboard, skipping the login screen for already-logged-in users.
  Future<Widget> _resolveStartScreen() async {
    final token = await AuthStorage.readToken();
    if (token == null || token.isEmpty) return const LoginScreen();

    final user = await _apiService.getMe();
    if (user == null) {
      await AuthStorage.clear();
      return const LoginScreen();
    }

    switch (user['role']) {
      case 'admin':
        return const DashboardScreen();
      case 'owner':
        return OwnerDashboardScreen(flatNo: user['flatNumber'] ?? '---');
      default:
        await AuthStorage.clear();
        return const LoginScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.apartment, size: 90, color: Colors.blue),
            SizedBox(height: 20),
            Text('SURYA APARTMENT', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blueAccent)),
            SizedBox(height: 10),
            Text('Maintenance Management System', style: TextStyle(fontSize: 14, color: Colors.grey)),
            SizedBox(height: 40),
            CircularProgressIndicator(),
            SizedBox(height: 15),
            Text('Loading...', style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
