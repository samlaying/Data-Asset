import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/expense.dart';
import '../services/api_service.dart';

class AccountScreen extends StatefulWidget {
  final void Function(String, {dynamic params}) onNavigate;

  const AccountScreen({super.key, required this.onNavigate});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  List<Expense> expenses = [];
  DateTime currentMonth = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadExpenses();
  }

  Future<void> _loadExpenses() async {
    final data = await api.getExpensesByMonth(currentMonth.year, currentMonth.month);
    if (mounted) setState(() => expenses = data);
  }

  void _changeMonth(int delta) {
    setState(() {
      currentMonth = DateTime(currentMonth.year, currentMonth.month + delta);
    });
    _loadExpenses();
  }

  @override
  Widget build(BuildContext context) {
    final totalSpent = expenses.fold<double>(0, (sum, e) => sum + e.amount);
    final monthStr = DateFormat('yyyy年MM月').format(currentMonth);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 80, left: 24, right: 24, bottom: 120),
        child: Column(
          children: [
            // Month navigation
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () => _changeMonth(-1),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(Icons.chevron_left, color: Colors.grey),
                  ),
                ),
                const SizedBox(width: 16),
                Text(monthStr, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                const SizedBox(width: 16),
                GestureDetector(
                  onTap: () => _changeMonth(1),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(Icons.chevron_right, color: Colors.grey),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            const Text('Monthly Expenditure', style: TextStyle(color: Colors.grey, fontSize: 14, fontWeight: FontWeight.w500)),
            const SizedBox(height: 8),
            Text(
              '¥${totalSpent.toStringAsFixed(0)}',
              style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 40),

            // Expense list
            ...expenses.map((exp) {
              String dateStr = '';
              try {
                final dt = DateTime.parse(exp.date);
                dateStr = DateFormat('MM月dd日 HH:mm').format(dt);
              } catch (_) {}

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFB778).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: const Icon(Icons.restaurant, color: Color(0xFFFFB778), size: 24),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              exp.description ?? exp.category,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(dateStr, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                          ],
                        ),
                      ),
                      Text(
                        '-¥${exp.amount.toStringAsFixed(0)}',
                        style: const TextStyle(color: Colors.red, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
