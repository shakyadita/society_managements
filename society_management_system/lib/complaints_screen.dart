import 'package:flutter/material.dart';
import 'api_service.dart';

class ComplaintsScreen extends StatefulWidget {
  const ComplaintsScreen({super.key});

  @override
  _ComplaintsScreenState createState() => _ComplaintsScreenState();
}

class _ComplaintsScreenState extends State<ComplaintsScreen> {
  final ApiService _apiService = ApiService();
  List complaints = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadComplaints();
  }

  void _loadComplaints() async {
    final data = await _apiService.getComplaints();
    setState(() {
      complaints = data;
      _isLoading = false;
    });
  }

  void _showAddComplaintDialog() {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    final flatController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Complaint'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Title')),
            TextField(controller: descController, decoration: const InputDecoration(labelText: 'Description')),
            TextField(controller: flatController, decoration: const InputDecoration(labelText: 'Flat No')),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              bool success = await _apiService.addComplaint({
                'title': titleController.text,
                'description': descController.text,
                'flat_no': flatController.text,
              });
              if (!mounted) return;
              Navigator.pop(context);
              if (success) _loadComplaints();
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Complaints')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: complaints.length,
              itemBuilder: (context, index) {
                return ListTile(
                  title: Text(complaints[index]['title']),
                  subtitle: Text('${complaints[index]['description']} (Flat: ${complaints[index]['flat_no']})'),
                  trailing: Text(complaints[index]['status'] ?? 'Pending'),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddComplaintDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}