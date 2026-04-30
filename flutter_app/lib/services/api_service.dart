import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/item.dart';
import '../models/expense.dart';
import '../models/stats.dart';

class ApiService {
  // TODO: Replace with your actual backend URL
  // Use 10.0.2.2 for Android emulator, localhost for iOS simulator
  static const String baseUrl = 'http://10.0.2.2:3000/api';

  // --- Items ---

  Future<List<Item>> getItems({String? category}) async {
    final url = category != null
        ? Uri.parse('$baseUrl/items?category=${Uri.encodeComponent(category)}')
        : Uri.parse('$baseUrl/items');
    final res = await http.get(url);
    final List data = jsonDecode(res.body);
    return data.map((e) => Item.fromJson(e)).toList();
  }

  Future<Item> getItem(int id) async {
    final res = await http.get(Uri.parse('$baseUrl/items/$id'));
    return Item.fromJson(jsonDecode(res.body));
  }

  Future<int> createItem(Item item) async {
    final res = await http.post(
      Uri.parse('$baseUrl/items'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(item.toJson()),
    );
    return jsonDecode(res.body)['id'];
  }

  Future<void> updateItem(int id, Item item) async {
    await http.put(
      Uri.parse('$baseUrl/items/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(item.toJson()),
    );
  }

  Future<void> deleteItem(int id) async {
    await http.delete(Uri.parse('$baseUrl/items/$id'));
  }

  // --- Expenses ---

  Future<List<Expense>> getExpenses() async {
    final res = await http.get(Uri.parse('$baseUrl/expenses'));
    final List data = jsonDecode(res.body);
    return data.map((e) => Expense.fromJson(e)).toList();
  }

  Future<List<Expense>> getExpensesByMonth(int year, int month) async {
    final res = await http
        .get(Uri.parse('$baseUrl/expenses/month/$year/$month'));
    final List data = jsonDecode(res.body);
    return data.map((e) => Expense.fromJson(e)).toList();
  }

  Future<int> createExpense(Expense expense) async {
    final res = await http.post(
      Uri.parse('$baseUrl/expenses'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(expense.toJson()),
    );
    return jsonDecode(res.body)['id'];
  }

  // --- Stats ---

  Future<Stats> getStats() async {
    final res = await http.get(Uri.parse('$baseUrl/stats'));
    return Stats.fromJson(jsonDecode(res.body));
  }
}

final api = ApiService();
