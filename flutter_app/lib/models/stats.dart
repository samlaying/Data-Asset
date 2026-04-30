import 'item.dart';

class CategoryCount {
  final String category;
  final int count;

  CategoryCount({required this.category, required this.count});

  factory CategoryCount.fromJson(Map<String, dynamic> json) {
    return CategoryCount(
      category: json['category'] ?? '',
      count: json['count'] ?? 0,
    );
  }
}

class ExpenseCategory {
  final String category;
  final double total;

  ExpenseCategory({required this.category, required this.total});

  factory ExpenseCategory.fromJson(Map<String, dynamic> json) {
    return ExpenseCategory(
      category: json['category'] ?? '',
      total: (json['total'] ?? 0).toDouble(),
    );
  }
}

class Stats {
  final int totalItems;
  final double totalValue;
  final List<CategoryCount> categoryDistribution;
  final List<ExpenseCategory> expenseDistribution;
  final double monthlySpent;
  final List<Item> recentItems;

  Stats({
    this.totalItems = 0,
    this.totalValue = 0,
    this.categoryDistribution = const [],
    this.expenseDistribution = const [],
    this.monthlySpent = 0,
    this.recentItems = const [],
  });

  factory Stats.fromJson(Map<String, dynamic> json) {
    return Stats(
      totalItems: json['totalItems'] ?? 0,
      totalValue: (json['totalValue'] ?? 0).toDouble(),
      categoryDistribution: (json['categoryDistribution'] as List?)
              ?.map((e) => CategoryCount.fromJson(e))
              .toList() ??
          [],
      expenseDistribution: (json['expenseDistribution'] as List?)
              ?.map((e) => ExpenseCategory.fromJson(e))
              .toList() ??
          [],
      monthlySpent: (json['monthlySpent'] ?? 0).toDouble(),
      recentItems: (json['recentItems'] as List?)
              ?.map((e) => Item.fromJson(e))
              .toList() ??
          [],
    );
  }
}
