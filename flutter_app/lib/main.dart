import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/camera_screen.dart';
import 'screens/item_list_screen.dart';
import 'screens/result_screen.dart';
import 'screens/item_detail_screen.dart';
import 'screens/add_expense_sheet.dart';
import 'screens/account_screen.dart';
import 'screens/stats_screen.dart';
import 'widgets/bottom_nav.dart';

void main() {
  runApp(const DataAssetApp());
}

class DataAssetApp extends StatelessWidget {
  const DataAssetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Data Asset',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFFB778),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'SF Pro Display',
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  String _activeTab = 'home';
  String _currentPage = 'home';
  Map<String, dynamic>? _params;

  void _navigate(String name, {dynamic params}) {
    setState(() {
      _currentPage = name;
      _params = params as Map<String, dynamic>?;
      if (['home', 'camera', 'expense', 'stats'].contains(name)) {
        _activeTab = name;
      }
    });
  }

  bool get _showBottomNav => ['home', 'expense', 'stats'].contains(_currentPage);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(child: _buildPage()),
          if (_showBottomNav) BottomNav(activeTab: _activeTab, onTabChanged: (tab) => _navigate(tab)),
        ],
      ),
    );
  }

  Widget _buildPage() {
    switch (_currentPage) {
      case 'home':
        return HomeScreen(onNavigate: _navigate);
      case 'camera':
        return CameraScreen(onNavigate: _navigate);
      case 'itemList':
        return ItemListScreen(
          category: _params?['category'] ?? '',
          onNavigate: _navigate,
        );
      case 'result':
        return ResultScreen(data: _params ?? {}, onNavigate: _navigate);
      case 'itemDetail':
        return ItemDetailScreen(
          id: _params?['id'] ?? 0,
          onNavigate: _navigate,
        );
      case 'addExpense':
        return AddExpenseSheet(onNavigate: _navigate);
      case 'expense':
        return AccountScreen(onNavigate: _navigate);
      case 'stats':
        return StatsScreen(onNavigate: _navigate);
      default:
        return HomeScreen(onNavigate: _navigate);
    }
  }
}
