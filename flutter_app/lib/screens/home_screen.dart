import 'package:flutter/material.dart';
import '../models/stats.dart';
import '../services/api_service.dart';
import '../widgets/bottom_nav.dart';

class HomeScreen extends StatefulWidget {
  final void Function(String, {dynamic params}) onNavigate;

  const HomeScreen({super.key, required this.onNavigate});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Stats? stats;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final data = await api.getStats();
    if (mounted) setState(() => stats = data);
  }

  static const _categories = [
    _CategoryItem(name: '衣橱', icon: Icons.checkroom, color: Colors.blue),
    _CategoryItem(name: '办公用品', icon: Icons.laptop, color: Colors.amber),
    _CategoryItem(name: '厨具', icon: Icons.restaurant, color: Colors.pink),
    _CategoryItem(name: '电子设备', icon: Icons.smartphone, color: Colors.indigo),
    _CategoryItem(name: '书籍', icon: Icons.menu_book, color: Colors.green),
    _CategoryItem(name: '其他', icon: Icons.inventory_2_outlined, color: Colors.grey),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 80, left: 24, right: 24, bottom: 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(
              '我的物品',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 34,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              '共 ${stats?.totalItems ?? 0} 件物品',
              style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 32),

            // Search bar
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(28),
              ),
              child: const TextField(
                decoration: InputDecoration(
                  hintText: '搜索物品...',
                  hintStyle: TextStyle(color: Colors.grey),
                  prefixIcon: Icon(Icons.search, color: Colors.grey),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(height: 40),

            // Stats cards
            Row(
              children: [
                _StatCard(
                  icon: Icons.bar_chart,
                  iconBgColor: const Color(0xFFFFB778).withOpacity(0.1),
                  iconColor: const Color(0xFFFFB778),
                  label: '本月新增',
                  value: '${stats?.totalItems ?? 0} 件',
                ),
                const SizedBox(width: 16),
                _StatCard(
                  icon: Icons.receipt_long,
                  iconBgColor: Colors.white.withOpacity(0.2),
                  iconColor: Colors.white,
                  label: '总价值估算',
                  value: '¥${_formatNumber(stats?.totalValue ?? 0)}',
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFB778), Color(0xFFE8913A)],
                  ),
                  isLightText: true,
                ),
              ],
            ),
            const SizedBox(height: 40),

            // Category list
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: _categories.map((cat) {
                  return InkWell(
                    onTap: () => widget.onNavigate('itemList', params: {'category': cat.name}),
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: cat.color,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(cat.icon, color: Colors.white, size: 22),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              cat.name,
                              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w500),
                            ),
                          ),
                          Text(
                            '${_getCountForCategory(cat.name)}',
                            style: const TextStyle(color: Colors.grey, fontSize: 15),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 48),

            // Tips banner
            Container(
              height: 192,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(32),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFFFB778), Color(0xFFE8913A)],
                ),
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(32),
                      child: Image.network(
                        'https://images.unsplash.com/photo-1513519245088-0e12902e5a38?auto=format&fit=crop&q=80',
                        fit: BoxFit.cover,
                        color: Colors.white.withOpacity(0.3),
                        colorBlendMode: BlendMode.lighten,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 32,
                    bottom: 32,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'TIPS',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          '整理您的生活，从记录开始。',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  int _getCountForCategory(String name) {
    if (stats == null) return 0;
    for (final cat in stats!.categoryDistribution) {
      if (cat.category == name) return cat.count;
    }
    return 0;
  }

  String _formatNumber(double value) {
    return value.toStringAsFixed(value.truncateToDouble() == value ? 0 : 2);
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconBgColor;
  final Color iconColor;
  final String label;
  final String value;
  final LinearGradient? gradient;
  final bool isLightText;

  const _StatCard({
    required this.icon,
    required this.iconBgColor,
    required this.iconColor,
    required this.label,
    required this.value,
    this.gradient,
    this.isLightText = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: gradient,
            color: gradient == null ? Colors.white : null,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: iconColor, size: 24),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: isLightText ? Colors.white70 : Colors.grey,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: isLightText ? Colors.white : Colors.black87,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryItem {
  final String name;
  final IconData icon;
  final Color color;

  const _CategoryItem({
    required this.name,
    required this.icon,
    required this.color,
  });
}
