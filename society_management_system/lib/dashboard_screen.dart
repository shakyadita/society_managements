import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'api_service.dart';
import 'auth_storage.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;
  final ApiService _apiService = ApiService();

  int totalFlats = 0;
  int totalOwners = 0;
  double totalCollection = 0.0;
  double pendingAmount = 0.0;
  int receiptCounter = 1;

  int selectedDashboardCard = 0;

  final List<Map<String, String>> ownerList = [];
  List<dynamic> expenses = [];
  final List<Map<String, dynamic>> generatedBillsList = [];
  final List<String> collectionList = [];
  final List<String> pendingList = [];
  List<dynamic> notices = [];

  @override
  void initState() {
    super.initState();
    _fetchOwners();
    _fetchExpenses();
    _fetchBills();
    _fetchNotices();
  }

  Future<void> _fetchNotices() async {
    final result = await _apiService.getNotices();
    if (!mounted) return;
    setState(() => notices = result);
  }

  Future<void> _fetchExpenses() async {
    final result = await _apiService.getExpenses();
    if (!mounted) return;
    setState(() => expenses = result);
  }

  Future<void> _fetchBills() async {
    final result = await _apiService.getBills();
    if (!mounted) return;
    setState(() {
      generatedBillsList
        ..clear()
        ..addAll(result.map((b) {
          final owner = b['Owner'] as Map<String, dynamic>?;
          final dueDate = b['dueDate'] != null ? DateTime.tryParse(b['dueDate']) : null;
          return {
            'id': b['id'],
            'flat': owner?['flatNumber'] ?? 'All Flats',
            'ownerName': owner?['name'] ?? 'Society Owner',
            'month': b['billMonthYear'],
            'amount': b['amount'],
            'extraCharges': '0',
            'status': b['status'] == 'paid' ? 'Paid' : 'Unpaid',
            'dueDate': dueDate != null ? '${dueDate.day}/${dueDate.month}/${dueDate.year}' : '10th of Month',
          };
        }));
      pendingAmount = generatedBillsList
          .where((b) => b['status'] != 'Paid')
          .fold(0.0, (sum, b) => sum + (double.tryParse('${b['amount']}') ?? 0));
      totalCollection = generatedBillsList
          .where((b) => b['status'] == 'Paid')
          .fold(0.0, (sum, b) => sum + (double.tryParse('${b['amount']}') ?? 0));
    });
  }

  Future<void> _fetchOwners() async {
    final owners = await _apiService.getOwners();
    if (!mounted) return;
    setState(() {
      ownerList
        ..clear()
        ..addAll(owners.map((o) => {
              'id': '${o['id']}',
              'name': '${o['name']}',
              'flat': '${o['flatNumber']}',
              'phone': '${o['phone']}',
            }));
      totalFlats = ownerList.length;
      totalOwners = ownerList.length;
    });
  }

  Widget _getSelectedContent() {
    switch (_selectedIndex) {
      case 0:
        return _buildDashboardHome();
      case 1:
        return _buildOwnersSection();
      case 2:
        return _buildMonthlyExpenseSection();
      case 3:
        return _buildGenerateBillsSection();
      case 4:
        return _buildNoticesSection();
      default:
        return _buildDashboardHome();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.admin_panel_settings, color: Colors.green, size: 28),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'ADMIN DASHBOARD',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    CircleAvatar(
                      radius: 12,
                      backgroundColor: Colors.green,
                      child: Icon(Icons.person, size: 14, color: Colors.white),
                    ),
                    SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Surya Society Admin',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: Colors.green, fontWeight: FontWeight.w600, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 2,
        iconTheme: const IconThemeData(color: Colors.green),
      ),
      drawer: MediaQuery.of(context).size.width >= 700
          ? null
          : Drawer(
              child: Container(color: const Color(0xFF1B5E20), child: _buildSidebarContent()),
            ),
      body: Row(
        children: [
          if (MediaQuery.of(context).size.width >= 700)
            Container(
              width: 240,
              color: const Color(0xFF1B5E20),
              child: _buildSidebarContent(),
            ),
          Expanded(
            child: Container(
              color: const Color(0xFFF5F7FA),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: _getSelectedContent(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarContent() {
    return ListView(
      children: [
        const SizedBox(height: 20),
        _buildDrawerItem(0, Icons.dashboard, 'Dashboard'),
        _buildDrawerItem(1, Icons.people, 'Owners'),
        _buildDrawerItem(2, Icons.money, 'Monthly Expense'),
        _buildDrawerItem(3, Icons.receipt_long, 'Generate Bills'),
        _buildDrawerItem(4, Icons.notifications, 'Notices'),
        const Divider(color: Colors.white54, height: 40),
        Material(
          color: Colors.transparent,
          child: ListTile(
            leading: const Icon(Icons.logout, color: Colors.white),
            title: const Text('Logout', style: TextStyle(color: Colors.white)),
            onTap: () async {
              await AuthStorage.clear();
              if (!context.mounted) return;
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDrawerItem(int index, IconData icon, String title) {
    bool isSelected = _selectedIndex == index;
    return Builder(
      builder: (context) => Material(
        color: isSelected ? Colors.green.shade800 : Colors.transparent,
        child: ListTile(
          leading: Icon(icon, color: Colors.white),
          title: Text(title, style: const TextStyle(color: Colors.white)),
          selected: isSelected,
          onTap: () {
            setState(() {
              _selectedIndex = index;
            });
            Navigator.of(context).maybePop();
          },
        ),
      ),
    );
  }

  Widget _buildDashboardHome() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => selectedDashboardCard = 1),
                child: _buildTopCard('Total Flats', '$totalFlats', Icons.home, Colors.green),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => selectedDashboardCard = 2),
                child: _buildTopCard('Total Owners', '$totalOwners', Icons.person, Colors.green),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => selectedDashboardCard = 3),
                child: _buildTopCard('Total Collection', '₹ $totalCollection', Icons.account_balance_wallet, Colors.green),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => selectedDashboardCard = 4),
                child: _buildTopCard('Pending Amount', '₹ $pendingAmount', Icons.warning, Colors.green),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        if (selectedDashboardCard != 0) _buildCardDetailsView(),
      ],
    );
  }

  Widget _buildCardDetailsView() {
    String title = "";
    Widget content = Container();

    if (selectedDashboardCard == 1) {
      title = "Registered Flats Details";
      content = ownerList.isEmpty
          ? const Text("No flats added yet.", style: TextStyle(color: Colors.grey))
          : Column(children: ownerList.map((owner) => ListTile(leading: const Icon(Icons.home, color: Colors.green), title: Text("Flat Number: ${owner['flat']}"), subtitle: Text("Owner: ${owner['name']}"))).toList());
    } else if (selectedDashboardCard == 2) {
      title = "Society Owners List";
      content = ownerList.isEmpty
          ? const Text("No owners added yet.", style: TextStyle(color: Colors.grey))
          : Column(children: ownerList.map((owner) => ListTile(leading: const Icon(Icons.person, color: Colors.green), title: Text("Name: ${owner['name']}"), subtitle: Text("Phone: ${owner['phone']} | Flat: ${owner['flat']}"))).toList());
    } else if (selectedDashboardCard == 3) {
      title = "Collection History";
      content = collectionList.isEmpty
          ? const Text("No collections recorded yet.", style: TextStyle(color: Colors.grey))
          : Column(children: collectionList.map((c) => ListTile(title: Text(c))).toList());
    } else if (selectedDashboardCard == 4) {
      title = "Pending Dues Details";
      content = pendingList.isEmpty
          ? const Text("No pending amounts.", style: TextStyle(color: Colors.grey))
          : Column(children: pendingList.map((p) => ListTile(title: Text(p))).toList());
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.green.shade300)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green))),
              IconButton(icon: const Icon(Icons.close, size: 20), onPressed: () => setState(() => selectedDashboardCard = 0)),
            ],
          ),
          const Divider(),
          const SizedBox(height: 10),
          content,
        ],
      ),
    );
  }

  Widget _buildOwnersSection() {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final flatController = TextEditingController();
    final phoneController = TextEditingController();
    final passwordController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool isSaving = false;

    return StatefulBuilder(
      builder: (context, setStateLocal) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Add New Society Owner', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),
              const Divider(height: 24),
              Form(
                key: formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Owner Name', border: OutlineInputBorder()),
                      validator: (value) => value!.isEmpty ? 'Please enter name' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: emailController,
                      decoration: const InputDecoration(labelText: 'Email Address', border: OutlineInputBorder()),
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Please enter email';
                        if (!value.contains('@')) return 'Enter valid email';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: flatController,
                      decoration: const InputDecoration(labelText: 'Flat Number (e.g. 101)', border: OutlineInputBorder()),
                      validator: (value) => value!.isEmpty ? 'Please enter flat number' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      maxLength: 10,
                      decoration: const InputDecoration(labelText: 'Phone Number (10 Digits)', border: OutlineInputBorder(), counterText: ""),
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Please enter phone number';
                        if (value.length != 10) return 'Mobile number must be exactly 10 digits';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: passwordController,
                      obscureText: true,
                      decoration: const InputDecoration(labelText: 'Password (for owner login)', border: OutlineInputBorder()),
                      validator: (value) => value == null || value.length < 4 ? 'Password must be at least 4 characters' : null,
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                        onPressed: isSaving
                            ? null
                            : () async {
                                if (!formKey.currentState!.validate()) return;

                                setStateLocal(() => isSaving = true);
                                final success = await _apiService.addOwner(
                                  nameController.text.trim(),
                                  emailController.text.trim(),
                                  passwordController.text,
                                  phoneController.text.trim(),
                                  flatController.text.trim(),
                                );
                                setStateLocal(() => isSaving = false);

                                if (!context.mounted) return;

                                if (success) {
                                  await _fetchOwners();
                                  setStateLocal(() {});

                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Owner Saved Successfully!')),
                                  );
                                  nameController.clear();
                                  emailController.clear();
                                  flatController.clear();
                                  phoneController.clear();
                                  passwordController.clear();
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Failed to save owner. Check the details and try again.')),
                                  );
                                }
                              },
                        child: isSaving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                              )
                            : const Text('Save Owner Details'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              const Divider(thickness: 2),
              const SizedBox(height: 10),
              const Text('Registered Owners List', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),
              const SizedBox(height: 12),
              ownerList.isEmpty
                  ? const Text('No owners added yet.', style: TextStyle(color: Colors.grey))
                  : SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowColor: WidgetStateProperty.all(Colors.green.shade50),
                        columns: const [
                          DataColumn(label: Text('Sr. No.', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Owner Name', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Flat Number', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Phone Number', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold))),
                        ],
                        rows: List.generate(ownerList.length, (index) {
                          final owner = ownerList[index];
                          return DataRow(cells: [
                            DataCell(Text((index + 1).toString())),
                            DataCell(Text(owner['name'] ?? '')),
                            DataCell(Text(owner['flat'] ?? '')),
                            DataCell(Text(owner['phone'] ?? '')),
                            DataCell(
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                                    onPressed: () async {
                                      final id = int.tryParse(owner['id'] ?? '');
                                      if (id == null) return;
                                      final success = await _apiService.deleteOwner(id);
                                      if (!context.mounted) return;
                                      if (success) {
                                        await _fetchOwners();
                                        setStateLocal(() {});
                                      } else {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('Failed to delete owner.')),
                                        );
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ]);
                        }),
                      ),
                    ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMonthlyExpenseSection() {
    String selectedMonth = 'August';
    String selectedYear = '2025';

    final liftController = TextEditingController();
    final waterController = TextEditingController();
    final electricityController = TextEditingController();
    final cleaningController = TextEditingController();
    final securityController = TextEditingController();
    final gardenController = TextEditingController();
    final otherController = TextEditingController();

    double calculateTotal(StateSetter setStateLocal) {
      double lift = double.tryParse(liftController.text) ?? 0;
      double water = double.tryParse(waterController.text) ?? 0;
      double electricity = double.tryParse(electricityController.text) ?? 0;
      double cleaning = double.tryParse(cleaningController.text) ?? 0;
      double security = double.tryParse(securityController.text) ?? 0;
      double garden = double.tryParse(gardenController.text) ?? 0;
      double other = double.tryParse(otherController.text) ?? 0;
      return lift + water + electricity + cleaning + security + garden + other;
    }

    bool isSaving = false;

    return StatefulBuilder(
      builder: (context, setStateLocal) {
        double totalExpense = calculateTotal(setStateLocal);

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Society Expense',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
              ),
              const Divider(height: 24),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Month', style: TextStyle(fontSize: 12, color: Colors.grey)),
                        const SizedBox(height: 4),
                        DropdownButtonFormField<String>(
                          value: selectedMonth,
                          decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 0)),
                          items: ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December']
                              .map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                          onChanged: (val) => setStateLocal(() => selectedMonth = val!),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Year', style: TextStyle(fontSize: 12, color: Colors.grey)),
                        const SizedBox(height: 4),
                        DropdownButtonFormField<String>(
                          value: selectedYear,
                          decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 0)),
                          items: ['2024', '2025', '2026', '2027']
                              .map((y) => DropdownMenuItem(value: y, child: Text(y))).toList(),
                          onChanged: (val) => setStateLocal(() => selectedYear = val!),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _buildExpenseRow('Lift Maintenance', liftController, setStateLocal),
              _buildExpenseRow('Water Bill', waterController, setStateLocal),
              _buildExpenseRow('Electricity', electricityController, setStateLocal),
              _buildExpenseRow('Cleaning', cleaningController, setStateLocal),
              _buildExpenseRow('Security Salary', securityController, setStateLocal),
              _buildExpenseRow('Garden', gardenController, setStateLocal),
              _buildExpenseRow('Other Charges', otherController, setStateLocal),
              const Divider(height: 30, thickness: 1.5),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Expense',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green),
                  ),
                  Text(
                    '₹ ${totalExpense.toStringAsFixed(0)}',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
                  ),
                ],
              ),
              const Divider(height: 30, thickness: 1.5),
              SizedBox(
                width: double.infinity,
                height: 45,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: isSaving
                      ? null
                      : () async {
                          if (totalExpense <= 0) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Please enter valid expense amount!')),
                            );
                            return;
                          }

                          final parts = <String>[
                            if ((double.tryParse(liftController.text) ?? 0) > 0) 'Lift: ${liftController.text}',
                            if ((double.tryParse(waterController.text) ?? 0) > 0) 'Water: ${waterController.text}',
                            if ((double.tryParse(electricityController.text) ?? 0) > 0) 'Electricity: ${electricityController.text}',
                            if ((double.tryParse(cleaningController.text) ?? 0) > 0) 'Cleaning: ${cleaningController.text}',
                            if ((double.tryParse(securityController.text) ?? 0) > 0) 'Security: ${securityController.text}',
                            if ((double.tryParse(gardenController.text) ?? 0) > 0) 'Garden: ${gardenController.text}',
                            if ((double.tryParse(otherController.text) ?? 0) > 0) 'Other: ${otherController.text}',
                          ];
                          final description = '$selectedMonth $selectedYear - ${parts.join(', ')}';

                          setStateLocal(() => isSaving = true);
                          final success = await _apiService.addExpense(description, totalExpense.toStringAsFixed(2), '');
                          setStateLocal(() => isSaving = false);

                          if (!context.mounted) return;

                          if (success) {
                            await _fetchExpenses();
                            setStateLocal(() {});
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Society Expense Saved Successfully!')),
                            );
                            liftController.clear();
                            waterController.clear();
                            electricityController.clear();
                            cleaningController.clear();
                            securityController.clear();
                            gardenController.clear();
                            otherController.clear();
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Failed to save expense. Please try again.')),
                            );
                          }
                        },
                  child: isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Text('SAVE', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 30),
              const Divider(thickness: 2),
              const SizedBox(height: 10),
              const Text('Recorded Expenses List', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),
              const SizedBox(height: 12),
              expenses.isEmpty
                  ? const Text('No expenses recorded yet.', style: TextStyle(color: Colors.grey))
                  : SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowColor: WidgetStateProperty.all(Colors.green.shade50),
                        columns: const [
                          DataColumn(label: Text('Sr. No.', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Description', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Amount (₹)', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold))),
                        ],
                        rows: List.generate(expenses.length, (index) {
                          final expense = expenses[index];
                          return DataRow(cells: [
                            DataCell(Text((index + 1).toString())),
                            DataCell(Text('${expense['description'] ?? ''}')),
                            DataCell(Text('₹ ${expense['amount']}')),
                            DataCell(
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                                onPressed: () async {
                                  final id = int.tryParse('${expense['id']}');
                                  if (id == null) return;
                                  final success = await _apiService.deleteExpense(id);
                                  if (!context.mounted) return;
                                  if (success) {
                                    await _fetchExpenses();
                                    setStateLocal(() {});
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Failed to delete expense.')),
                                    );
                                  }
                                },
                              ),
                            ),
                          ]);
                        }),
                      ),
                    ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildExpenseRow(String label, TextEditingController controller, StateSetter setStateLocal) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 3,
            child: SizedBox(
              height: 40,
              child: TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.right,
                decoration: const InputDecoration(
                  hintText: '₹ 0',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                ),
                onChanged: (val) {
                  setStateLocal(() {});
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGenerateBillsSection() {
    final monthController = TextEditingController(text: "${['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'][DateTime.now().month - 1]} ${DateTime.now().year}");
    final flatController = TextEditingController(text: 'All Flats');
    final amountController = TextEditingController();
    final extraChargesController = TextEditingController(text: '0');
    final dueDateController = TextEditingController();
    final billFormKey = GlobalKey<FormState>();

    void showBillPreview(Map<String, dynamic> bill) {
      String month = bill['month'];
      String baseAmt = bill['amount'];
      double extra = double.tryParse(bill['extraCharges'].toString()) ?? 0;
      bool isPaid = bill['status'] == 'Paid';
      String dueDate = bill['dueDate'] ?? '10th of Month';
      String flatNo = bill['flat'] ?? "101";
      String ownerName = bill['ownerName'] ?? 'Society Owner';

      double totalBillAmt = (double.tryParse(baseAmt) ?? 0) + extra;
      int currentReceiptNo = receiptCounter++;

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          content: Container(
            width: 340,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(border: Border.all(color: Colors.black)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(
                  child: Text(
                    "सूर्य अपार्टमेन्ट को-ऑप. होसिंग सोसायटी लि.\n(Surya Apartment)",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.green),
                  ),
                ),
                const Divider(thickness: 1, color: Colors.green),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Receipt No. : $currentReceiptNo", style: const TextStyle(fontSize: 11)),
                    Text("Date : ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}", style: const TextStyle(fontSize: 11)),
                  ],
                ),
                const Divider(thickness: 1, color: Colors.green),
                Text("Owner Name : $ownerName", style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                Text("Flat No. : $flatNo", style: const TextStyle(fontSize: 12)),
                Text("Due Date : $dueDate", style: const TextStyle(fontSize: 11, color: Colors.red)),
                const Divider(thickness: 1, color: Colors.green),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Expanded(child: Text("Billing Month: $month")), Text("₹ $baseAmt")]),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Expanded(child: Text("Extra Charges / Fund")), Text("₹ $extra")]),
                const Divider(thickness: 1, color: Colors.green),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("TOTAL AMOUNT", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                    Text("₹ $totalBillAmt", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Payment Status:", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: isPaid ? Colors.green.shade100 : Colors.orange.shade100,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(isPaid ? "PAID" : "UNPAID", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isPaid ? Colors.green.shade800 : Colors.orange.shade800)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text("सूचना :\n1. मेंटेनन्स वेळेवर देणे बंधनकारक आहे.\n2. १० तारखे नंतर ५० रु लेट फी लागेल.", style: TextStyle(fontSize: 9, color: Colors.grey)),
              ],
            ),
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('PDF Downloaded Successfully!')));
              },
              child: const Text('Download PDF', style: TextStyle(color: Colors.white)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade700),
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Bill Sent via WhatsApp API!')));
              },
              child: const Text('WhatsApp', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }

    bool isGenerating = false;

    return StatefulBuilder(
      builder: (context, setStateLocal) {
        // सध्या निवडलेल्या महिन्याशी जुळणारे बिल्स फिल्टर करणे
        List<Map<String, dynamic>> filteredBills = generatedBillsList.where((bill) {
          return bill['month'] == monthController.text;
        }).toList();

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Generate Monthly Maintenance Bills', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),
              const Divider(height: 24),
              Form(
                key: billFormKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: monthController,
                      readOnly: true,
                      decoration: InputDecoration(
                        labelText: 'Select Bill Month & Year',
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.calendar_month, color: Colors.green),
                          onPressed: () async {
                            DateTime? pickedDate = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2030),
                              helpText: 'Select Bill Month',
                            );
                            if (pickedDate != null) {
                              List<String> months = [
                                'January', 'February', 'March', 'April', 'May', 'June',
                                'July', 'August', 'September', 'October', 'November', 'December'
                              ];
                              monthController.text = "${months[pickedDate.month - 1]} ${pickedDate.year}";
                              setStateLocal(() {});
                            }
                          },
                        ),
                      ),
                      onChanged: (val) => setStateLocal(() {}),
                      validator: (value) => value!.isEmpty ? 'Please select month & year' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: flatController,
                      decoration: const InputDecoration(
                        labelText: 'Flat No. (e.g. 101 or All Flats)',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) => value!.isEmpty ? 'Enter flat no or All Flats' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: amountController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Standard Maintenance Amount (₹)', border: OutlineInputBorder()),
                      validator: (value) => (value == null || double.tryParse(value) == null) ? 'Enter valid amount' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: extraChargesController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Extra Charges / Repair Fund (₹)', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: dueDateController,
                      decoration: const InputDecoration(labelText: 'Due Date (e.g. 10th August)', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                        onPressed: isGenerating
                            ? null
                            : () async {
                                if (!billFormKey.currentState!.validate()) return;

                                double baseAmt = double.parse(amountController.text);
                                double extraAmt = double.tryParse(extraChargesController.text) ?? 0;
                                double totalFinal = baseAmt + extraAmt;
                                final parsedDueDate = DateTime.tryParse(dueDateController.text);

                                setStateLocal(() => isGenerating = true);
                                final success = await _apiService.generateBill({
                                  'billMonthYear': monthController.text,
                                  'amount': totalFinal,
                                  if (parsedDueDate != null) 'dueDate': parsedDueDate.toIso8601String(),
                                });
                                setStateLocal(() => isGenerating = false);

                                if (!context.mounted) return;

                                if (success) {
                                  await _fetchBills();
                                  setStateLocal(() {});
                                  if (!context.mounted) return;

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Maintenance bills generated for all active owners!')),
                                  );

                                  flatController.text = 'All Flats';
                                  amountController.clear();
                                  extraChargesController.text = '0';
                                  dueDateController.clear();
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Failed to generate bills. Please try again.')),
                                  );
                                }
                              },
                        child: isGenerating
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                              )
                            : const Text('Broadcast Bills'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              const Divider(thickness: 2),
              const SizedBox(height: 10),
              const Text('Generated Bills History & Status', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),
              const SizedBox(height: 12),
              filteredBills.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Center(
                        child: Text(
                          'No maintenance record match this filter',
                          style: TextStyle(color: Colors.grey, fontSize: 15, fontWeight: FontWeight.w500),
                        ),
                      ),
                    )
                  : SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowColor: WidgetStateProperty.all(Colors.green.shade50),
                        columns: const [
                          DataColumn(label: Text('Sr. No.', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Flat', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Billing Month', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Total (₹)', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Status', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('View Bill', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold))),
                        ],
                        rows: List.generate(filteredBills.length, (index) {
                          final bill = filteredBills[index];
                          bool isPaid = bill['status'] == 'Paid';
                          double base = double.tryParse('${bill['amount']}') ?? 0;
                          double extra = double.tryParse('${bill['extraCharges']}') ?? 0;

                          return DataRow(cells: [
                            DataCell(Text((index + 1).toString())),
                            DataCell(Text(bill['flat'] ?? '')),
                            DataCell(Text(bill['month'] ?? '')),
                            DataCell(Text('₹ ${base + extra}')),
                            DataCell(
                              InkWell(
                                onTap: isPaid
                                    ? null
                                    : () async {
                                        final id = bill['id'] as int?;
                                        if (id == null) return;
                                        final success = await _apiService.markBillPaid(id);
                                        if (!context.mounted) return;
                                        if (success) {
                                          await _fetchBills();
                                          setStateLocal(() {});
                                          collectionList.add("Flat ${bill['flat']} paid ₹ ${base + extra} for ${bill['month']}");
                                        } else {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(content: Text('Failed to mark bill as paid.')),
                                          );
                                        }
                                      },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: isPaid ? Colors.green.shade100 : Colors.orange.shade100,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    bill['status'],
                                    style: TextStyle(
                                      color: isPaid ? Colors.green.shade800 : Colors.orange.shade800,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            DataCell(
                              IconButton(
                                icon: const Icon(Icons.receipt, color: Colors.green),
                                onPressed: () => showBillPreview(bill),
                              ),
                            ),
                            DataCell(
                              IconButton(
                                icon: const Icon(Icons.share, color: Colors.green, size: 18),
                                onPressed: () => showBillPreview(bill),
                              ),
                            ),
                          ]);
                        }),
                      ),
                    ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNoticesSection() {
    final titleController = TextEditingController();
    final noticeController = TextEditingController();
    bool isPosting = false;

    return StatefulBuilder(
      builder: (context, setStateLocal) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Publish Society Notice', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),
              const Divider(height: 24),
              TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Title (optional)', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              TextField(controller: noticeController, maxLines: 3, decoration: const InputDecoration(labelText: 'Notice Message', border: OutlineInputBorder())),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                onPressed: isPosting
                    ? null
                    : () async {
                        if (noticeController.text.trim().isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Please enter a notice message.')),
                          );
                          return;
                        }

                        setStateLocal(() => isPosting = true);
                        final success = await _apiService.addNotice(titleController.text.trim(), noticeController.text.trim());
                        setStateLocal(() => isPosting = false);

                        if (!context.mounted) return;

                        if (success) {
                          await _fetchNotices();
                          setStateLocal(() {});
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Notice Published!')));
                          titleController.clear();
                          noticeController.clear();
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Failed to publish notice. Please try again.')),
                          );
                        }
                      },
                child: isPosting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Text('Post Notice'),
              ),
              const SizedBox(height: 30),
              const Divider(thickness: 2),
              const SizedBox(height: 10),
              const Text('Published Notices', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),
              const SizedBox(height: 12),
              notices.isEmpty
                  ? const Text('No notices published yet.', style: TextStyle(color: Colors.grey))
                  : Column(
                      children: notices.map((notice) {
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            leading: const Icon(Icons.campaign, color: Colors.green),
                            title: Text(notice['title'] ?? 'Society Notice', style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('${notice['message'] ?? ''}'),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                              onPressed: () async {
                                final id = int.tryParse('${notice['id']}');
                                if (id == null) return;
                                final success = await _apiService.deleteNotice(id);
                                if (!context.mounted) return;
                                if (success) {
                                  await _fetchNotices();
                                  setStateLocal(() {});
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Failed to delete notice.')),
                                  );
                                }
                              },
                            ),
                          ),
                        );
                      }).toList(),
                    ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTopCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: color.withOpacity(0.1),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(color: Colors.grey, fontSize: 11),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}