import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/stats.dart';
import '../services/api_service.dart';

class StatsScreen extends StatefulWidget {
  final void Function(String, {dynamic params}) onNavigate;

  const StatsScreen({super.key, required this.onNavigate});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  Stats? stats;

  static const _colors = [
    Color(0xFFFFB778),
    Color(0xFF3B82F6),
    Color(0xFFF43F5E),
    Color(0xFF10B981),
    Color(0xFF6366F1),
    Color(0xFF64748B),
  ];

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final data = await api.getStats();
    if (mounted) setState(() => stats = data);
  }

  @override
  Widget build(BuildContext context) {
    if (stats == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: Color(0xFFFFB778))),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 80, left: 24, right: 24, bottom: 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Total value card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(32),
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'TOTAL VALUE',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '¥${stats!.totalValue.toStringAsFixed(0)}',
                    style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.bar_chart, size: 14, color: Colors.green),
                        SizedBox(width: 4),
                        Text('+12.5% vs Last Period', style: TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Items count & monthly spent
            Row(
              children: [
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Total Items', style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 4),
                              Text('${stats!.totalItems}', style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const Align(alignment: Alignment.bottomRight, child: Icon(Icons.inventory_2, color: Color(0xFFFFB778), size: 32)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFFB778), Color(0xFFE8913A)],
                        ),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Monthly Spent', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 4),
                              Text(
                                '¥${stats!.monthlySpent.toStringAsFixed(0)}',
                                style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                            ],
                          ),
                          const Align(alignment: Alignment.bottomRight, child: Icon(Icons.receipt_long, color: Colors.white, size: 32)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),

            // Category distribution
            const Text('Categories', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  // Progress bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      height: 24,
                      child: Row(
                        children: stats!.categoryDistribution.isEmpty
                            ? [Expanded(child: Container(color: const Color(0xFFF1F5F9)))]
                            : stats!.categoryDistribution.map((cat) {
                                final idx = stats!.categoryDistribution.indexOf(cat);
                                final percent = stats!.totalItems > 0 ? cat.count / stats!.totalItems : 0.0;
                                return Expanded(
                                  flex: (percent * 100).round().clamp(1, 100),
                                  child: Container(color: _colors[idx % _colors.length]),
                                );
                              }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Legend
                  Wrap(
                    spacing: 16,
                    runSpacing: 12,
                    children: stats!.categoryDistribution.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final cat = entry.value;
                      final percent = stats!.totalItems > 0
                          ? ((cat.count / stats!.totalItems) * 100).round()
                          : 0;
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: _colors[idx % _colors.length],
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(cat.category, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                          const SizedBox(width: 4),
                          Text('$percent%', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                        ],
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),

            // Recent items
            const Text('Recent Additions', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            SizedBox(
              height: 260,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: stats!.recentItems.length,
                separatorBuilder: (_, __) => const SizedBox(width: 16),
                itemBuilder: (context, index) {
                  final item = stats!.recentItems[index];
                  return SizedBox(
                    width: 176,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: Container(
                              color: const Color(0xFFF1F5F9),
                              child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                                  ? Image.network(
                                      item.imageUrl!,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => const Icon(Icons.inventory_2, color: Colors.grey),
                                    )
                                  : const Icon(Icons.inventory_2, color: Colors.grey),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          item.name,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '¥${item.price.toStringAsFixed(0)}',
                          style: const TextStyle(color: Color(0xFFFFB778), fontWeight: FontWeight.w600, fontSize: 12),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
