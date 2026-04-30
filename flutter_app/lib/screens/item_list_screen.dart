import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/item.dart';
import '../services/api_service.dart';

class ItemListScreen extends StatefulWidget {
  final String category;
  final void Function(String, {dynamic params}) onNavigate;

  const ItemListScreen({
    super.key,
    required this.category,
    required this.onNavigate,
  });

  @override
  State<ItemListScreen> createState() => _ItemListScreenState();
}

class _ItemListScreenState extends State<ItemListScreen> {
  List<Item> items = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    final data = await api.getItems(category: widget.category);
    if (mounted) setState(() { items = data; loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    final totalSpent = items.fold<double>(0, (sum, item) => sum + item.price);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 80, left: 16, right: 16, bottom: 120),
        child: Column(
          children: [
            // Top bar
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                child: Container(
                  height: 64,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.7),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () => widget.onNavigate('home'),
                        child: const Row(
                          children: [
                            Icon(Icons.arrow_back, color: Color(0xFFFFB778), size: 20),
                            SizedBox(width: 8),
                            Text('返回', style: TextStyle(color: Color(0xFFFFB778), fontWeight: FontWeight.w500)),
                          ],
                        ),
                      ),
                      Text(widget.category, style: const TextStyle(fontWeight: FontWeight.w600)),
                      Row(
                        children: [
                          const Icon(Icons.search, color: Color(0xFFFFB778), size: 20),
                          const SizedBox(width: 16),
                          GestureDetector(
                            onTap: () => widget.onNavigate('camera'),
                            child: const Icon(Icons.add, color: Color(0xFFFFB778), size: 20),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Total spending card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('总支出 (本月)', style: TextStyle(color: Colors.grey, fontSize: 14, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 4),
                      Text(
                        '¥${totalSpent.toStringAsFixed(0)}',
                        style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.pink.shade50,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text('+12.5%', style: TextStyle(color: Colors.pink, fontSize: 12, fontWeight: FontWeight.w600)),
                      ),
                      const SizedBox(height: 4),
                      const Text('对比上月', style: TextStyle(color: Colors.grey, fontSize: 10)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Items list
            if (loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: CircularProgressIndicator(color: Color(0xFFFFB778)),
              )
            else if (items.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 80),
                child: Text('暂无物品', style: TextStyle(color: Colors.grey, fontSize: 16)),
              )
            else
              ...items.map((item) {
                String dateStr = '未知日期';
                if (item.createdAt != null) {
                  try {
                    final dt = DateTime.parse(item.createdAt!);
                    dateStr = DateFormat('yyyy年MM月dd日').format(dt);
                  } catch (_) {}
                }
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GestureDetector(
                    onTap: () => widget.onNavigate('itemDetail', params: {'id': item.id}),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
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
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              width: 64,
                              height: 64,
                              color: const Color(0xFFF1F5F9),
                              child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                                  ? (item.imageUrl!.startsWith('http')
                                      ? Image.network(item.imageUrl!, fit: BoxFit.cover)
                                      : Image.asset(item.imageUrl!, fit: BoxFit.cover))
                                  : const Icon(Icons.inventory_2_outlined, color: Colors.grey),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        item.name,
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Text(
                                      '¥${item.price.toStringAsFixed(0)}',
                                      style: const TextStyle(color: Color(0xFFFFB778), fontWeight: FontWeight.bold, fontSize: 18),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(dateStr, style: const TextStyle(color: Colors.grey, fontSize: 14)),
                              ],
                            ),
                          ),
                        ],
                      ),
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
