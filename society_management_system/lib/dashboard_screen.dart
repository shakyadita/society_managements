import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'api_service.dart';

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

  int selectedDashboardCard = 0;

  final List<Map<String, String>> ownerList = [];
  final List<Map<String, String>> expenseList = [];
  final List<Map<String, dynamic>> generatedBillsList = [];
  final List<String> collectionList = [];
  final List<String> pendingList = [];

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
      body: Row(
        children: [
          Container(
            width: 240,
            color: const Color(0xFF1B5E20),
            child: ListView(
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
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => const LoginScreen()),
                      );
                    },
                  ),
                ),
              ],
            ),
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

  Widget _buildDrawerItem(int index, IconData icon, String title) {
    bool isSelected = _selectedIndex == index;
    return Material(
      color: isSelected ? Colors.green.shade800 : Colors.transparent,
      child: ListTile(
        leading: Icon(icon, color: Colors.white),
        title: Text(title, style: const TextStyle(color: Colors.white)),
        selected: isSelected,
        onTap: () {
          setState(() {
            _selectedIndex = index;
          });
        },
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
    final passwordController = TextEditingController(text: '123456');
    final flatController = TextEditingController();
    final phoneController = TextEditingController();
    final formKey = GlobalKey<FormState>();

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
                      decoration: const InputDecoration(labelText: 'Email Address (For Database Login)', border: OutlineInputBorder()),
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
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                        onPressed: () async {
                          if (formKey.currentState!.validate()) {
                            bool isSaved = await _apiService.addOwner(
                              nameController.text,
                              emailController.text,
                              passwordController.text,
                              phoneController.text,
                              flatController.text,
                            );

                            if (isSaved) {
                              setState(() {
                                totalFlats += 1;
                                totalOwners += 1;
                                ownerList.add({
                                  'name': nameController.text,
                                  'flat': flatController.text,
                                  'phone': phoneController.text,
                                });
                              });
                              setStateLocal(() {});
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Owner Saved to MySQL Database Successfully!')),
                              );
                              nameController.clear();
                              emailController.clear();
                              flatController.clear();
                              phoneController.clear();
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Failed to save owner to database! Check server.')),
                              );
                            }
                          }
                        },
                        child: const Text('Save Owner Details'),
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
                                    onPressed: () {
                                      setState(() {
                                        ownerList.removeAt(index);
                                        totalFlats -= 1;
                                        totalOwners -= 1;
                                      });
                                      setStateLocal(() {});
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
                  onPressed: () async {
                    if (totalExpense <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please enter valid expense amount!')),
                      );
                      return;
                    }

                    bool isSaved = await _apiService.addExpense(
                      'Maintenance Expense for $selectedMonth $selectedYear',
                      totalExpense.toString(),
                      DateTime.now().toIso8601String().split('T')[0],
                    );

                    if (isSaved) {
                      setState(() {
                        expenseList.add({
                          'month': '$selectedMonth $selectedYear',
                          'amount': totalExpense.toString(),
                        });
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Society Expense Saved to Database Successfully!')),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Failed to save expense to database!')),
                      );
                    }
                  },
                  child: const Text('SAVE TO DATABASE', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 30),
              const Divider(thickness: 2),
              const SizedBox(height: 10),
              const Text('Recorded Expenses List', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),
              const SizedBox(height: 12),
              expenseList.isEmpty
                  ? const Text('No expenses recorded yet.', style: TextStyle(color: Colors.grey))
                  : SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowColor: WidgetStateProperty.all(Colors.green.shade50),
                        columns: const [
                          DataColumn(label: Text('Sr. No.', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Month & Year', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Total Amount (₹)', style: TextStyle(fontWeight: FontWeight.bold))),
                        ],
                        rows: List.generate(expenseList.length, (index) {
                          final expense = expenseList[index];
                          return DataRow(cells: [
                            DataCell(Text((index + 1).toString())),
                            DataCell(Text(expense['month'] ?? '')),
                            DataCell(Text('₹ ${expense['amount']}')),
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
    final monthController = TextEditingController();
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
      String ownerName = ownerList.firstWhere((o) => o['flat'] == flatNo, orElse: () => {'name': 'Society Owner'})['name']!;

      double totalBillAmt = (double.tryParse(baseAmt) ?? 0) + extra;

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
                    "समर्थ सगा अपार्टमेंट को-ऑप. होसिंग सोसायटी लि.\n(Surya Apartment)",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.green),
                  ),
                ),
                const Divider(thickness: 1, color: Colors.green),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Receipt No. : 210", style: TextStyle(fontSize: 11)),
                    Text("Date : ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}", style: const TextStyle(fontSize: 11)),
                  ],
                ),
                const Divider(thickness: 1, color: Colors.green),
                Text("Owner Name : $ownerName", style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                Text("Flat No. : $flatNo", style: const TextStyle(fontSize: 12)),
                Text("Due Date : $dueDate", style: const TextStyle(fontSize: 11, color: Colors.red)),
                const Divider(thickness: 1, color: Colors.green),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text("Billing Month: $month"), Text("₹ $baseAmt")]),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text("Extra Charges / Fund"), Text("₹ $extra")]),
                const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text("Water & Maintenance"), Text("₹ 500")]),
                const Divider(thickness: 1, color: Colors.green),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("TOTAL AMOUNT", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                    Text("₹ ${totalBillAmt + 500}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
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

    return StatefulBuilder(
      builder: (context, setStateLocal) {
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
                              firstDate: DateTime(2022),
                              lastDate: DateTime.now(),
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
                      validator: (value) => value!.isEmpty ? 'Please select month & year' : null,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextFormField(
                            controller: flatController,
                            decoration: const InputDecoration(
                              labelText: 'Flat No. (e.g. 101 or All Flats)',
                              border: OutlineInputBorder(),
                            ),
                            validator: (value) => value!.isEmpty ? 'Enter flat no or All Flats' : null,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: DropdownButtonFormField<String>(
                            decoration: const InputDecoration(
                              labelText: 'Select from List',
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 15),
                            ),
                            items: [
                              const DropdownMenuItem(value: 'All Flats', child: Text('All Flats')),
                              ...ownerList.map((o) => DropdownMenuItem(value: o['flat'], child: Text('Flat ${o['flat']}'))),
                            ],
                            onChanged: (val) {
                              if (val != null) {
                                flatController.text = val;
                                setStateLocal(() {});
                              }
                            },
                          ),
                        ),
                      ],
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
                        onPressed: () {
                          if (billFormKey.currentState!.validate()) {
                            double baseAmt = double.parse(amountController.text);
                            double extraAmt = double.tryParse(extraChargesController.text) ?? 0;
                            double totalFinal = baseAmt + extraAmt;

                            var newBill = {
                              'month': monthController.text,
                              'amount': baseAmt.toString(),
                              'extraCharges': extraAmt.toString(),
                              'dueDate': dueDateController.text.isEmpty ? '10th' : dueDateController.text,
                              'status': 'Unpaid',
                              'flat': flatController.text,
                            };

                            setState(() {
                              pendingAmount += totalFinal;
                              generatedBillsList.add(newBill);
                            });
                            setStateLocal(() {});
                            
                            showBillPreview(newBill);

                            monthController.clear();
                            flatController.text = 'All Flats';
                            amountController.clear();
                            extraChargesController.text = '0';
                            dueDateController.clear();
                          }
                        },
                        child: const Text('Broadcast Bills'),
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
              generatedBillsList.isEmpty
                  ? const Text('No bills generated yet.', style: TextStyle(color: Colors.grey))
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
                        rows: List.generate(generatedBillsList.length, (index) {
                          final bill = generatedBillsList[index];
                          bool isPaid = bill['status'] == 'Paid';
                          double base = double.tryParse(bill['amount']) ?? 0;
                          double extra = double.tryParse(bill['extraCharges']) ?? 0;

                          return DataRow(cells: [
                            DataCell(Text((index + 1).toString())),
                            DataCell(Text(bill['flat'] ?? '')),
                            DataCell(Text(bill['month'] ?? '')),
                            DataCell(Text('₹ ${base + extra}')),
                            DataCell(
                              InkWell(
                                onTap: () {
                                  setState(() {
                                    bill['status'] = isPaid ? 'Unpaid' : 'Paid';
                                    if (bill['status'] == 'Paid') {
                                      pendingAmount -= (base + extra);
                                      totalCollection += (base + extra);
                                      collectionList.add("Flat ${bill['flat']} paid ₹ ${base + extra} for ${bill['month']}");
                                    } else {
                                      pendingAmount += (base + extra);
                                      totalCollection -= (base + extra);
                                    }
                                  });
                                  setStateLocal(() {});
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
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.share, color: Colors.green, size: 18),
                                    onPressed: () => showBillPreview(bill),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red, size: 18),
                                    onPressed: () {
                                      setState(() {
                                        if (!isPaid) {
                                          pendingAmount -= (base + extra);
                                        }
                                        generatedBillsList.removeAt(index);
                                      });
                                      setStateLocal(() {});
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

  Widget _buildNoticesSection() {
    final noticeController = TextEditingController();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Publish Society Notice', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),
          const Divider(height: 24),
          TextField(controller: noticeController, maxLines: 3, decoration: const InputDecoration(labelText: 'Notice Message', border: OutlineInputBorder())),
          const SizedBox(height: 16),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Notice Published!')));
              noticeController.clear();
            },
            child: const Text('Post Notice'),
          ),
        ],
      ),
    );
  }

  Widget _buildTopCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.1),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              const SizedBox(height: 4),
              Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
            ],
          ),
        ],
      ),
    );
  }
}