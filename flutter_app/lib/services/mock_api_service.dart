import '../models/item.dart';
import '../models/expense.dart';
import '../models/stats.dart';

/// 模拟API服务 - 用于开发和测试
/// 当后端API不可用时使用
class MockApiService {
  // --- 模拟数据 ---

  static final List<Item> _mockItems = [
    Item(
      id: 1,
      name: 'MacBook Pro 16"',
      category: 'electronics',
      subCategory: 'laptop',
      price: 18999.0,
      imageUrl: 'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=400',
      note: '主要工作电脑',
      createdAt: '2024-01-15',
    ),
    Item(
      id: 2,
      name: 'iPhone 15 Pro',
      category: 'electronics',
      subCategory: 'phone',
      price: 7999.0,
      imageUrl: 'https://images.unsplash.com/photo-1592750475338-74b7b21085ab?w=400',
      note: '主力手机',
      createdAt: '2024-02-20',
    ),
    Item(
      id: 3,
      name: 'Sony A7 IV',
      category: 'electronics',
      subCategory: 'camera',
      price: 16999.0,
      imageUrl: 'https://images.unsplash.com/photo-1516035069371-29a1b244cc32?w=400',
      note: '主要拍摄设备',
      createdAt: '2024-01-10',
    ),
    Item(
      id: 4,
      name: 'Herman Miller Aeron',
      category: 'furniture',
      subCategory: 'chair',
      price: 8999.0,
      imageUrl: 'https://images.unsplash.com/photo-1580480055273-228ff5388ef8?w=400',
      note: '人体工学椅',
      createdAt: '2023-12-05',
    ),
    Item(
      id: 5,
      name: 'Dell U2723QE',
      category: 'electronics',
      subCategory: 'monitor',
      price: 3999.0,
      imageUrl: 'https://images.unsplash.com/photo-1527443224154-c4a3942d3acf?w=400',
      note: '4K显示器',
      createdAt: '2024-01-20',
    ),
    Item(
      id: 6,
      name: 'iPad Pro 12.9"',
      category: 'electronics',
      subCategory: 'tablet',
      price: 8499.0,
      imageUrl: 'https://images.unsplash.com/photo-1544244015-0df4b3ffc6b0?w=400',
      note: '用于绘画和阅读',
      createdAt: '2024-03-01',
    ),
  ];

  static final List<Expense> _mockExpenses = [
    Expense(
      id: 1,
      amount: 299.0,
      category: '餐饮',
      date: '2024-05-01',
      description: '团队聚餐',
    ),
    Expense(
      id: 2,
      amount: 158.0,
      category: '交通',
      date: '2024-05-02',
      description: '打车费用',
    ),
    Expense(
      id: 3,
      amount: 499.0,
      category: '购物',
      date: '2024-05-03',
      description: '办公用品',
    ),
    Expense(
      id: 4,
      amount: 89.0,
      category: '娱乐',
      date: '2024-05-04',
      description: '电影票',
    ),
  ];

  // --- API方法 ---

  Future<List<Item>> getItems({String? category}) async {
    await Future.delayed(const Duration(milliseconds: 500)); // 模拟网络延迟

    if (category != null) {
      return _mockItems.where((item) => item.category == category).toList();
    }
    return _mockItems;
  }

  Future<Item> getItem(int id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _mockItems.firstWhere((item) => item.id == id);
  }

  Future<int> createItem(Item item) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final newId = _mockItems.length + 1;
    final newItem = Item(
      id: newId,
      name: item.name,
      category: item.category,
      subCategory: item.subCategory,
      price: item.price,
      imageUrl: item.imageUrl,
      note: item.note,
      createdAt: DateTime.now().toString(),
    );
    _mockItems.add(newItem);
    return newId;
  }

  Future<void> updateItem(int id, Item item) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final index = _mockItems.indexWhere((i) => i.id == id);
    if (index != -1) {
      _mockItems[index] = item;
    }
  }

  Future<void> deleteItem(int id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _mockItems.removeWhere((item) => item.id == id);
  }

  Future<List<Expense>> getExpenses() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return _mockExpenses;
  }

  Future<List<Expense>> getExpensesByMonth(int year, int month) async {
    await Future.delayed(const Duration(milliseconds: 300));

    // 构建目标月份的字符串格式
    final targetMonth = '$year-${month.toString().padLeft(2, '0')}';

    return _mockExpenses.where((expense) {
      return expense.date.startsWith(targetMonth);
    }).toList();
  }

  Future<int> createExpense(Expense expense) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final newId = _mockExpenses.length + 1;
    final newExpense = Expense(
      id: newId,
      amount: expense.amount,
      category: expense.category,
      date: expense.date,
      description: expense.description,
      createdAt: DateTime.now().toString(),
    );
    _mockExpenses.add(newExpense);
    return newId;
  }

  Future<Stats> getStats() async {
    await Future.delayed(const Duration(milliseconds: 600));

    // 计算总价值
    final totalValue = _mockItems.fold<double>(
      0,
      (sum, item) => sum + item.price,
    );

    // 计算月度支出 (简单处理，使用当前月份)
    final now = DateTime.now();
    final currentMonth = '${now.year}-${now.month.toString().padLeft(2, '0')}';

    final monthlyExpenses = _mockExpenses.where((expense) {
      return expense.date.startsWith(currentMonth);
    }).toList();

    final monthlySpent = monthlyExpenses.fold<double>(
      0,
      (sum, expense) => sum + expense.amount,
    );

    // 按类别分组
    final categoryMap = <String, int>{};
    for (var item in _mockItems) {
      categoryMap[item.category] = (categoryMap[item.category] ?? 0) + 1;
    }

    final categoryDistribution = categoryMap.entries.map((entry) {
      return CategoryCount(
        category: _getCategoryDisplayName(entry.key),
        count: entry.value,
      );
    }).toList();

    // 计算支出分布
    final expenseMap = <String, double>{};
    for (var expense in _mockExpenses) {
      expenseMap[expense.category] = (expenseMap[expense.category] ?? 0) + expense.amount;
    }

    final expenseDistribution = expenseMap.entries.map((entry) {
      return ExpenseCategory(
        category: entry.key,
        total: entry.value,
      );
    }).toList();

    // 最近添加的项目
    final recentItems = _mockItems.take(5).toList();

    return Stats(
      totalValue: totalValue,
      totalItems: _mockItems.length,
      monthlySpent: monthlySpent,
      categoryDistribution: categoryDistribution,
      expenseDistribution: expenseDistribution,
      recentItems: recentItems,
    );
  }

  String _getCategoryDisplayName(String category) {
    final displayNames = {
      'electronics': '电子产品',
      'furniture': '家具',
      'clothing': '服装',
      'books': '书籍',
      'sports': '运动用品',
      'other': '其他',
    };
    return displayNames[category] ?? category;
  }
}

/// 模拟API服务实例
final mockApi = MockApiService();
