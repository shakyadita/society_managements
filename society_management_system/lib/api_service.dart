import 'dart:convert';
import 'package:http/http.dart' as http;
import 'app_config.dart';
import 'auth_storage.dart';

class ApiService {
  final String baseUrl = AppConfig.baseUrl;

  Future<Map<String, String>> _headers({bool auth = true}) async {
    final headers = {'Content-Type': 'application/json'};
    if (auth) {
      final token = await AuthStorage.readToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  // Login API Call (works for both admin and owner - backend decides role)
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
        final token = data['token'] as String?;
        final user = data['user'] as Map<String, dynamic>?;
        if (token != null && user != null) {
          await AuthStorage.saveSession(
            token: token,
            role: user['role'] ?? '',
            name: user['name'],
            id: user['id'],
          );
        }
        return {
          'success': true,
          'user': user,
          'token': token,
          'message': data['message'],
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

  // Currently logged-in user's profile (validates the stored token)
  Future<Map<String, dynamic>?> getMe() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/me'), headers: await _headers());
      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return data['user'];
      }
    } catch (e) {
      print('Error fetching current user: $e');
    }
    return null;
  }

  // Dashboard Stats API Call
  Future<Map<String, dynamic>?> getDashboardStats() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/dashboard-stats'), headers: await _headers());
      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        return data['data'];
      }
    } catch (e) {
      print('Error fetching dashboard stats: $e');
    }
    return null;
  }

  // Get Owners API Call
  Future<List<dynamic>> getOwners() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/owners'), headers: await _headers());
      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true && data['data'] != null) {
        return data['data'];
      }
    } catch (e) {
      print('Error fetching owners: $e');
    }
    return [];
  }

  // Delete Owner API Call
  Future<bool> deleteOwner(int id) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/owners/$id'), headers: await _headers());
      final data = jsonDecode(response.body);
      return response.statusCode == 200 && data['success'] == true;
    } catch (e) {
      print('Error deleting owner: $e');
      return false;
    }
  }

  // Owner Add karnyachi API
  Future<bool> addOwner(String name, String email, String password, String phone, String flatNumber) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/owners'),
        headers: await _headers(),
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
          'phone': phone,
          'flatNumber': flatNumber,
        }),
      );

      final data = jsonDecode(response.body);
      return (response.statusCode == 200 || response.statusCode == 201) && data['success'] == true;
    } catch (e) {
      print('Error adding owner: $e');
      return false;
    }
  }

  // Get Expenses API Call
  Future<List<dynamic>> getExpenses() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/expenses'), headers: await _headers());
      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true && data['data'] != null) {
        return data['data'];
      }
    } catch (e) {
      print('Error fetching expenses: $e');
    }
    return [];
  }

  // Expense Add karnyachi API
  Future<bool> addExpense(String description, String amount, String date) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/expenses'),
        headers: await _headers(),
        body: jsonEncode({
          'description': description,
          'amount': amount,
          'date': date,
        }),
      );

      final data = jsonDecode(response.body);
      return (response.statusCode == 200 || response.statusCode == 201) && data['success'] == true;
    } catch (e) {
      print('Error adding expense: $e');
      return false;
    }
  }

  // Delete Expense API Call
  Future<bool> deleteExpense(int id) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/expenses/$id'), headers: await _headers());
      final data = jsonDecode(response.body);
      return response.statusCode == 200 && data['success'] == true;
    } catch (e) {
      print('Error deleting expense: $e');
      return false;
    }
  }

  // Get Bills API Call (admin, all owners)
  Future<List<dynamic>> getBills() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/bills'), headers: await _headers());
      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true && data['data'] != null) {
        return data['data'];
      }
    } catch (e) {
      print('Error fetching bills: $e');
    }
    return [];
  }

  // Bill Generate karnyachi API (expects: billMonthYear, amount, dueDate)
  Future<bool> generateBill(Map<String, dynamic> billData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/bills/generate'),
        headers: await _headers(),
        body: jsonEncode(billData),
      );
      final data = jsonDecode(response.body);
      return (response.statusCode == 200 || response.statusCode == 201) && data['success'] == true;
    } catch (e) {
      print('Error generating bill: $e');
      return false;
    }
  }

  // Mark Bill Paid API Call
  Future<bool> markBillPaid(int billId) async {
    try {
      final response = await http.put(Uri.parse('$baseUrl/bills/$billId/mark-paid'), headers: await _headers());
      final data = jsonDecode(response.body);
      return response.statusCode == 200 && data['success'] == true;
    } catch (e) {
      print('Error marking bill paid: $e');
      return false;
    }
  }

  // Get Notices API Call (admin + owner, both allowed to read)
  Future<List<dynamic>> getNotices() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/notices'), headers: await _headers());
      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true && data['data'] != null) {
        return data['data'];
      }
    } catch (e) {
      print('Error fetching notices: $e');
    }
    return [];
  }

  // Add Notice API Call (admin only)
  Future<bool> addNotice(String title, String message) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/notices'),
        headers: await _headers(),
        body: jsonEncode({'title': title, 'message': message}),
      );
      final data = jsonDecode(response.body);
      return (response.statusCode == 200 || response.statusCode == 201) && data['success'] == true;
    } catch (e) {
      print('Error adding notice: $e');
      return false;
    }
  }

  // Delete Notice API Call (admin only)
  Future<bool> deleteNotice(int id) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/notices/$id'), headers: await _headers());
      final data = jsonDecode(response.body);
      return response.statusCode == 200 && data['success'] == true;
    } catch (e) {
      print('Error deleting notice: $e');
      return false;
    }
  }

  // Get Complaints API
  Future<List<dynamic>> getComplaints() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/complaints'), headers: await _headers());
      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        if (data is List) {
          return data;
        } else if (data['success'] == true && data['data'] != null) {
          return data['data'];
        }
      }
    } catch (e) {
      print('Error fetching complaints: $e');
    }
    return [];
  }

  // Add Complaint API
  Future<bool> addComplaint(Map<String, dynamic> complaintData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/complaints'),
        headers: await _headers(),
        body: jsonEncode(complaintData),
      );

      final data = jsonDecode(response.body);
      return (response.statusCode == 200 || response.statusCode == 201) &&
          (data['success'] == true || data['success'] == null);
    } catch (e) {
      print('Error adding complaint: $e');
      return false;
    }
  }

  // Get My Bills API Call (owner, self-scoped)
  Future<List<dynamic>> getMyBills() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/owner/bills'), headers: await _headers());
      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true && data['data'] != null) {
        return data['data'];
      }
    } catch (e) {
      print('Error fetching my bills: $e');
    }
    return [];
  }

  // Get My Payments API Call (owner, self-scoped)
  Future<List<dynamic>> getMyPayments() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/owner/payments'), headers: await _headers());
      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true && data['data'] != null) {
        return data['data'];
      }
    } catch (e) {
      print('Error fetching my payments: $e');
    }
    return [];
  }
}
