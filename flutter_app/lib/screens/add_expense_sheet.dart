import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/expense.dart';
import '../services/api_service.dart';

class AddExpenseSheet extends StatefulWidget {
  final void Function(String, {dynamic params}) onNavigate;

  const AddExpenseSheet({super.key, required this.onNavigate});

  @override
  State<AddExpenseSheet> createState() => _AddExpenseSheetState();
}

class _AddExpenseSheetState extends State<AddExpenseSheet> {
  final _amountController = TextEditingController();
  final _descController = TextEditingController();
  String _category = '餐饮';

  static const _categories = [
    _ExpenseCat(id: '餐饮', icon: Icons.restaurant, color: Color(0xFFFFB778)),
    _ExpenseCat(id: '交通', icon: Icons.directions_car, color: Colors.blue),
    _ExpenseCat(id: '购物', icon: Icons.shopping_bag, color: Colors.pink),
    _ExpenseCat(id: '日用', icon: Icons.inventory_2_outlined, color: Colors.green),
    _ExpenseCat(id: '娱乐', icon: Icons.sports_esports, color: Colors.indigo),
    _ExpenseCat(id: '其他', icon: Icons.more_horiz, color: Colors.grey),
  ];

  Future<void> _handleSave() async {
    if (_amountController.text.isEmpty) return;
    await api.createExpense(
      Expense(
        amount: double.parse(_amountController.text),
        category: _category,
        description: _descController.text,
        date: DateTime.now().toIso8601String(),
      ),
    );
    widget.onNavigate('expense');
  }

  @override
  Widget build(BuildContext context) {
    final today = DateFormat('yyyy年MM月dd日').format(DateTime.now());

    return Scaffold(
      backgroundColor: Colors.black.withOpacity(0.4),
      body: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
          ),
          child: Column(
            children: [
              // Handle
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 8),
                child: Container(
                  width: 36,
                  height: 6,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              const Text('新增记录', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),

              // Amount
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      // Amount input
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          const Text('¥', style: TextStyle(color: Color(0xFFFFB778), fontSize: 30)),
                          const SizedBox(width: 4),
                          SizedBox(
                            width: 200,
                            child: TextField(
                              controller: _amountController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 60,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFFFFB778),
                                height: 1.1,
                              ),
                              decoration: const InputDecoration(
                                hintText: '0.00',
                                hintStyle: TextStyle(color: Color(0x33FFB778)),
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 40),

                      // Categories
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '选择分类',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: _categories.map((cat) {
                            final isActive = _category == cat.id;
                            return Padding(
                              padding: const EdgeInsets.only(right: 12),
                              child: GestureDetector(
                                onTap: () => setState(() => _category = cat.id),
                                child: Column(
                                  children: [
                                    AnimatedContainer(
                                      duration: const Duration(milliseconds: 200),
                                      width: 64,
                                      height: 64,
                                      decoration: BoxDecoration(
                                        color: isActive ? cat.color : const Color(0xFFF1F5F9),
                                        borderRadius: BorderRadius.circular(20),
                                        boxShadow: isActive
                                            ? [BoxShadow(color: cat.color.withOpacity(0.3), blurRadius: 10)]
                                            : null,
                                      ),
                                      child: Icon(cat.icon, color: isActive ? Colors.white : Colors.grey, size: 24),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      cat.id,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                                        color: isActive ? const Color(0xFFFFB778) : Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Date row
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today, color: Colors.grey, size: 20),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('日期', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                                  Text('今天, $today', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Description
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.edit, color: Colors.grey, size: 20),
                                const SizedBox(width: 12),
                                const Text('备注', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                              ],
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _descController,
                              maxLines: 2,
                              decoration: const InputDecoration(
                                hintText: '添加补充说明...',
                                hintStyle: TextStyle(color: Colors.grey),
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Save button
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _handleSave,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFB778),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('保存', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          SizedBox(width: 8),
                          Icon(Icons.check_circle, size: 20),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExpenseCat {
  final String id;
  final IconData icon;
  final Color color;
  const _ExpenseCat({required this.id, required this.icon, required this.color});
}
