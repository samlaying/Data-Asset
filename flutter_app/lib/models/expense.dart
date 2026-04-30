class Expense {
  final int? id;
  final double amount;
  final String category;
  final String? description;
  final String date;
  final String? createdAt;

  Expense({
    this.id,
    required this.amount,
    required this.category,
    this.description,
    required this.date,
    this.createdAt,
  });

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'],
      amount: (json['amount'] ?? 0).toDouble(),
      category: json['category'] ?? '',
      description: json['description'],
      date: json['date'] ?? '',
      createdAt: json['created_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'category': category,
      'description': description,
      'date': date,
    };
  }
}
