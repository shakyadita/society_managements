import 'package:flutter/material.dart';
import 'api_service.dart';
import 'auth_storage.dart';
import 'owner_login_screen.dart';

class OwnerDashboardScreen extends StatefulWidget {
  final String flatNo;

  const OwnerDashboardScreen({
    super.key,
    this.flatNo = "---",
  });

  @override
  _OwnerDashboardScreenState createState() => _OwnerDashboardScreenState();
}

class _OwnerDashboardScreenState extends State<OwnerDashboardScreen> {
  int _selectedIndex = 0;
  bool isLoading = true;
  final ApiService _apiService = ApiService();

  String ownerName = '';
  List<dynamic> bills = [];
  List<dynamic> payments = [];

  @override
  void initState() {
    super.initState();
    fetchOwnerDashboardData();
  }

  // Fetching real bills/payments/profile data from the backend using the stored auth token
  Future<void> fetchOwnerDashboardData() async {
    final results = await Future.wait([
      _apiService.getMe(),
      _apiService.getMyBills(),
      _apiService.getMyPayments(),
    ]);

    if (!mounted) return;
    setState(() {
      ownerName = (results[0] as Map<String, dynamic>?)?['name'] ?? 'Owner (${widget.flatNo})';
      bills = results[1] as List<dynamic>;
      payments = results[2] as List<dynamic>;
      isLoading = false;
    });
  }

  double _parseAmount(dynamic value) => double.tryParse('$value') ?? 0.0;

  double get _totalDue => bills
      .where((b) => b['status'] != 'paid')
      .fold(0.0, (sum, b) => sum + _parseAmount(b['amount']) + _parseAmount(b['penalty']));

  Map<String, dynamic>? get _latestBill => bills.isNotEmpty ? bills.first as Map<String, dynamic> : null;

  String get _lastPaymentDate {
    if (payments.isEmpty) return 'No Payment Yet';
    final date = payments.first['paymentDate'] as String?;
    if (date == null) return 'No Payment Yet';
    final parsed = DateTime.tryParse(date);
    return parsed == null ? date : '${parsed.day}/${parsed.month}/${parsed.year}';
  }

  @override
  Widget build(BuildContext context) {
    String flatInfo = widget.flatNo == "---" ? "Flat No: ---" : "Flat No: ${widget.flatNo}";

    return Scaffold(
      appBar: AppBar(
        title: const Text('OWNER DASHBOARD', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF0D47A1),
        foregroundColor: Colors.white,
      ),
      drawer: Drawer(
        child: Container(
          color: const Color(0xFF0D47A1),
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF0D47A1), Color(0xFF1565C0)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    const CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.white,
                      child: Icon(Icons.person, size: 32, color: Color(0xFF0D47A1)),
                    ),
                    const SizedBox(height: 10),
                    Text(ownerName, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 2),
                    Text(flatInfo, style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12)),
                  ],
                ),
              ),
              _buildDrawerItem(0, Icons.home_rounded, 'Home'),
              _buildDrawerItem(1, Icons.person_rounded, 'My Profile'),
              _buildDrawerItem(2, Icons.receipt_long_rounded, 'My Bills'),
              _buildDrawerItem(3, Icons.payment_rounded, 'Payment History'),
              _buildDrawerItem(4, Icons.download_rounded, 'Download Bill'),
              _buildDrawerItem(5, Icons.notifications_active_rounded, 'Notices'),
              _buildDrawerItem(6, Icons.report_problem_rounded, 'Complaints'),
              const Divider(color: Colors.white54, indent: 16, endIndent: 16),
              ListTile(
                leading: const Icon(Icons.logout_rounded, color: Colors.redAccent),
                title: const Text('Logout', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w600)),
                onTap: () async {
                  await AuthStorage.clear();
                  if (!context.mounted) return;
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const OwnerLoginScreen()),
                  );
                },
              ),
            ],
          ),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : _getSelectedScreenContent(flatInfo),
    );
  }

  Widget _buildDrawerItem(int index, IconData icon, String title) {
    bool isSelected = _selectedIndex == index;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: isSelected ? Colors.white.withOpacity(0.15) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        selected: isSelected,
        leading: Icon(icon, color: isSelected ? Colors.white : Colors.white70),
        title: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white70,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        onTap: () {
          setState(() {
            _selectedIndex = index;
          });
          Navigator.pop(context);
        },
      ),
    );
  }

  Widget _getSelectedScreenContent(String flatInfo) {
    final latestBillMonth = _latestBill?['billMonthYear'] ?? 'No Bills Yet';
    final billAmount = _parseAmount(_latestBill?['amount']);
    final pendingPenalty = _parseAmount(_latestBill?['penalty']);

    switch (_selectedIndex) {
      case 0:
        return _buildHomeContent(flatInfo);
      case 1:
        return _buildSimplePageContent('My Profile Details', Icons.person, 'Owner Name: $ownerName\nFlat Info: $flatInfo\nStatus: Active');
      case 2:
        return _buildSimplePageContent('My Bills', Icons.receipt_long, 'Current Month Bill: ₹ $billAmount\nPending Penalty: ₹ $pendingPenalty\nTotal Due: ₹ $_totalDue');
      case 3:
        return _buildSimplePageContent('Payment History', Icons.payment, 'Last Payment Status: $_lastPaymentDate');
      case 4:
        return _buildSimplePageContent('Download Bill', Icons.download, 'Your bill for $latestBillMonth is available.');
      case 5:
        return _buildSimplePageContent('Society Notices', Icons.notifications, 'Check society announcements here.');
      case 6:
        return _buildSimplePageContent('Complaints', Icons.report_problem, 'Manage your complaints here.');
      default:
        return _buildHomeContent(flatInfo);
    }
  }

  Widget _buildHomeContent(String flatInfo) {
    final latestBillMonth = _latestBill?['billMonthYear'] ?? 'No Bills Yet';
    final billAmount = _parseAmount(_latestBill?['amount']);
    final pendingPenalty = _parseAmount(_latestBill?['penalty']);
    final totalDue = _totalDue;
    final lastPaymentDate = _lastPaymentDate;
    final welcomeCard = _homeStatCard(
      child: Row(
        children: [
          const CircleAvatar(
            radius: 25,
            backgroundColor: Color(0xFF0D47A1),
            child: Icon(Icons.person, size: 30, color: Colors.white),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Welcome,', style: TextStyle(color: Colors.grey, fontSize: 12)),
                const SizedBox(height: 2),
                Text(ownerName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(flatInfo, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );

    final totalDueCard = _homeStatCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Total Due', style: TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 8),
          Text('₹ $totalDue', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red)),
        ],
      ),
    );

    final lastPaymentCard = _homeStatCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Last Payment', style: TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 8),
          Text(lastPaymentDate, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.green), overflow: TextOverflow.ellipsis),
        ],
      ),
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 600) {
                return Column(
                  children: [
                    SizedBox(width: double.infinity, child: welcomeCard),
                    const SizedBox(height: 16),
                    SizedBox(width: double.infinity, child: totalDueCard),
                    const SizedBox(height: 16),
                    SizedBox(width: double.infinity, child: lastPaymentCard),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 2, child: welcomeCard),
                  const SizedBox(width: 16),
                  Expanded(child: totalDueCard),
                  const SizedBox(width: 16),
                  Expanded(child: lastPaymentCard),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 450),
            child: _homeStatCard(
              width: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('My Latest Bill', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const Divider(height: 24),
                  _buildBillRow('Month', ': $latestBillMonth'),
                  const SizedBox(height: 10),
                  _buildBillRow('Bill Amount', ': ₹ $billAmount'),
                  const SizedBox(height: 10),
                  _buildBillRow('Pending', ': ₹ $pendingPenalty (Penalty)'),
                  const SizedBox(height: 10),
                  _buildBillRow('Total Due', ': ₹ ${billAmount + pendingPenalty}', isBold: true),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1565C0),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: () {},
                      child: const Text('VIEW / DOWNLOAD BILL', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _homeStatCard({required Widget child, double? width}) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 6, offset: const Offset(0, 3))],
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: child,
    );
  }

  Widget _buildSimplePageContent(String title, IconData icon, String description) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
        padding: const EdgeInsets.all(24),
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 6, offset: const Offset(0, 3))],
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(icon, size: 28, color: const Color(0xFF0D47A1)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0D47A1))),
                ),
              ],
            ),
            const Divider(height: 30),
            Text(description, style: const TextStyle(fontSize: 16, color: Colors.black87, height: 1.5)),
          ],
        ),
      ),
    );
  }

  Widget _buildBillRow(String label, String value, {bool isBold = false}) {
    return Row(
      children: [
        SizedBox(
          width: 100,
          child: Text(label, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal, color: Colors.grey[700])),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: isBold ? Colors.red : Colors.black87,
            ),
          ),
        ),
      ],
    );
  }
}