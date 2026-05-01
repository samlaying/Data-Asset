import 'package:flutter/material.dart';
import '../models/stats.dart';
import '../services/api_service.dart';
import '../services/mock_api_service.dart';
import '../config/api_config.dart';
import '../utils/network_diagnostics.dart';

class StatsScreen extends StatefulWidget {
  final void Function(String, {dynamic params}) onNavigate;

  const StatsScreen({super.key, required this.onNavigate});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  Stats? stats;
  String? errorMessage;
  bool isLoading = true;
  bool useMockData = false; // 是否使用模拟数据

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
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      debugPrint('正在加载统计数据...');
      debugPrint('使用${useMockData ? "模拟" : "真实"}API...');
      debugPrint('API地址: ${ApiConfig.baseUrl}');

      final data = useMockData
          ? await mockApi.getStats()
          : await api.getStats();

      if (mounted) {
        setState(() {
          stats = data;
          isLoading = false;
        });
        debugPrint('统计数据加载成功！');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = '加载失败: $e';
          isLoading = false;
        });
        debugPrint('加载统计数据失败: $e');
      }
    }
  }

  void _toggleDataSource() {
    setState(() {
      useMockData = !useMockData;
    });
    _loadStats();
  }

  Future<void> _runDiagnostics() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('正在运行网络诊断...'),
              ],
            ),
          ),
        ),
      ),
    );

    try {
      final results = await NetworkDiagnostics.runDiagnostics();

      if (mounted) {
        Navigator.pop(context); // 关闭加载对话框

        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('网络诊断结果'),
            content: SingleChildScrollView(
              child: Text(
                NetworkDiagnostics.generateDiagnosticsReport(results),
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('关闭'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  _loadStats();
                },
                child: const Text('重试'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // 关闭加载对话框

        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('诊断失败'),
            content: Text('运行诊断时出错: $e'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('关闭'),
              ),
            ],
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(color: Color(0xFFFFB778)),
              const SizedBox(height: 16),
              const Text(
                '正在加载统计数据...',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 8),
              Text(
                'API: ${ApiConfig.baseUrl}',
                style: const TextStyle(fontSize: 10, color: Colors.blueGrey),
              ),
            ],
          ),
        ),
      );
    }

    if (errorMessage != null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 64,
                  color: Colors.red,
                ),
                const SizedBox(height: 16),
                const Text(
                  '加载失败',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '调试信息:',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'API地址: ${ApiConfig.baseUrl}',
                        style: const TextStyle(fontSize: 11),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        '可能的原因:',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        '1. 后端服务器未启动\n2. API地址配置错误\n3. 网络连接问题\n4. 防火墙阻止连接',
                        style: TextStyle(fontSize: 11),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _loadStats,
                      icon: const Icon(Icons.refresh),
                      label: const Text('重新加载'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFB778),
                        foregroundColor: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: _runDiagnostics,
                      icon: const Icon(Icons.bug_report),
                      label: const Text('诊断'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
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

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('统计分析'),
        actions: [
          // 数据源切换按钮
          Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: useMockData ? Colors.orange.shade100 : Colors.blue.shade100,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  useMockData ? Icons.science : Icons.cloud,
                  size: 16,
                  color: useMockData ? Colors.orange : Colors.blue,
                ),
                const SizedBox(width: 4),
                Text(
                  useMockData ? '模拟数据' : '真实API',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: useMockData ? Colors.orange : Colors.blue,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.sync_alt),
            onPressed: _toggleDataSource,
            tooltip: '切换数据源',
          ),
        ],
      ),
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
