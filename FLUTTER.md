# Flutter Integration Guide

This guide provides the Flutter code to connect your existing UI to the Node.js backend.

## 1. Data Models

```dart
// item_model.dart
class Item {
  final int? id;
  final String name;
  final String category;
  final String? subCategory;
  final double price;
  final String? imageUrl;
  final String? note;
  final String? createdAt;

  Item({
    this.id,
    required this.name,
    required this.category,
    this.subCategory,
    required this.price,
    this.imageUrl,
    this.note,
    this.createdAt,
  });

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      id: json['id'],
      name: json['name'],
      category: json['category'],
      subCategory: json['sub_category'],
      price: (json['price'] as num).toDouble(),
      imageUrl: json['image_url'],
      note: json['note'],
      createdAt: json['created_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'category': category,
      'sub_category': subCategory,
      'price': price,
      'image_url': imageUrl,
      'note': note,
    };
  }
}

// expense_model.dart
class Expense {
  final int? id;
  final double amount;
  final String category;
  final String? description;
  final String date;

  Expense({
    this.id,
    required this.amount,
    required this.category,
    this.description,
    required this.date,
  });

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'],
      amount: (json['amount'] as num).toDouble(),
      category: json['category'],
      description: json['description'],
      date: json['date'],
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
```

## 2. API Service

```dart
// api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'item_model.dart';
import 'expense_model.dart';

class ApiService {
  static const String baseUrl = 'YOUR_SERVER_URL/api';

  // Items
  static Future<List<Item>> getItems({String? category}) async {
    final url = category != null 
      ? '$baseUrl/items?category=${Uri.encodeComponent(category)}'
      : '$baseUrl/items';
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      List data = json.decode(response.body);
      return data.map((item) => Item.fromJson(item)).toList();
    }
    throw Exception('Failed to load items');
  }

  static Future<void> createItem(Item item) async {
    await http.post(
      Uri.parse('$baseUrl/items'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(item.toJson()),
    );
  }

  // Expenses
  static Future<void> createExpense(Expense expense) async {
    await http.post(
      Uri.parse('$baseUrl/expenses'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(expense.toJson()),
    );
  }

  // Stats
  static Future<Map<String, dynamic>> getStats() async {
    final response = await http.get(Uri.parse('$baseUrl/stats'));
    if (response.statusCode == 200) {
      return json.decode(response.body);
    }
    throw Exception('Failed to load stats');
  }
}
```

## 3. Example Screen Integration (HomeScreen)

```dart
// home_screen.dart
class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Map<String, dynamic>? stats;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  _loadStats() async {
    final data = await ApiService.getStats();
    setState(() {
      stats = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Use stats['totalItems'] and stats['totalValue'] in your UI
      // ...
    );
  }
}
```

## 4. Database Setup (SQL)

The backend automatically creates these tables on startup:

```sql
-- Items Table
CREATE TABLE items (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  category TEXT NOT NULL,
  sub_category TEXT,
  price REAL,
  image_url TEXT,
  note TEXT,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- Expenses Table
CREATE TABLE expenses (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  amount REAL NOT NULL,
  category TEXT NOT NULL,
  description TEXT,
  date TEXT NOT NULL,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
```
