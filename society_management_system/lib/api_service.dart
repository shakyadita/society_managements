import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  final String baseUrl = "http://127.0.0.1:5001/api";

  // Login API Call
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        return {
          'success': true,
          'user': data['user'], 
          'message': data['message']
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Login failed'
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Server connection error: $e'
      };
    }
  }

  // Dashboard Stats API Call
  Future<Map<String, dynamic>?> getDashboardStats() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/dashboard-stats'));
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200 && data['success'] == true) {
        return data['data'];
      }
    } catch (e) {
      print('Error fetching dashboard stats: $e');
    }
    return null;
  }

  // 1. Owner Add karnyachi API (Added debug prints)
  Future<bool> addOwner(String name, String email, String password, String phone, String flatNumber) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/owners'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
          'phone': phone,
          'flatNumber': flatNumber,
        }),
      );
      
      print('--- ADD OWNER RESPONSE ---');
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');

      final data = jsonDecode(response.body);
      return (response.statusCode == 200 || response.statusCode == 201) && data['success'] == true;
    } catch (e) {
      print('Error adding owner: $e');
      return false;
    }
  }

  // 2. Expense Add karnyachi API (Added debug prints)
  Future<bool> addExpense(String description, String amount, String date) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/expenses'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'description': description,
          'amount': amount,
          'date': date,
        }),
      );

      print('--- ADD EXPENSE RESPONSE ---');
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');

      final data = jsonDecode(response.body);
      return (response.statusCode == 200 || response.statusCode == 201);
    } catch (e) {
      print('Error adding expense: $e');
      return false;
    }
  }

  // 3. Bill Generate karnyachi API
  Future<bool> generateBill(Map<String, dynamic> billData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/bills'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(billData),
      );
      final data = jsonDecode(response.body);
      return (response.statusCode == 200 || response.statusCode == 201) && (data['success'] == true || data['success'] == null);
    } catch (e) {
      print('Error generating bill: $e');
      return false;
    }
  }
}