import 'package:flutter/material.dart';
import 'owner_dashboard_screen.dart';

class OwnersScreen extends StatelessWidget {
  const OwnersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> ownersList = [
      {"name": "Rahul Sharma", "flat": "Flat No: A-202"},
      {"name": "Amit Patil", "flat": "Flat No: B-101"},
      {"name": "Priya Deshmukh", "flat": "Flat No: C-304"},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Society Owners'),
        backgroundColor: const Color(0xFF0D47A1),
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: ownersList.length,
        itemBuilder: (context, index) {
          final owner = ownersList[index];
          return Card(
            elevation: 2,
            margin: const EdgeInsets.only(bottom: 12),
            child: Material(
              color: Colors.white,
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFF0D47A1),
                  child: Icon(Icons.person, color: Colors.white),
                ),
                title: Text(owner["name"]!, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(owner["flat"]!),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const OwnerDashboardScreen(),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}