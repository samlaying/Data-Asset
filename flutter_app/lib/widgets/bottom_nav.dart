import 'package:flutter/material.dart';

class BottomNav extends StatelessWidget {
  final String activeTab;
  final ValueChanged<String> onTabChanged;

  const BottomNav({
    super.key,
    required this.activeTab,
    required this.onTabChanged,
  });

  static const _tabs = [
    _NavItem(id: 'home', label: 'Home', icon: Icons.home_outlined, activeIcon: Icons.home),
    _NavItem(id: 'camera', label: 'Camera', icon: Icons.camera_alt_outlined, activeIcon: Icons.camera_alt),
    _NavItem(id: 'expense', label: 'Expense', icon: Icons.receipt_long_outlined, activeIcon: Icons.receipt_long),
    _NavItem(id: 'stats', label: 'Stats', icon: Icons.bar_chart_outlined, activeIcon: Icons.bar_chart),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: _tabs.map((tab) {
          final isActive = activeTab == tab.id;
          return GestureDetector(
            onTap: () => onTabChanged(tab.id),
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isActive ? tab.activeIcon : tab.icon,
                    size: 24,
                    color: isActive ? const Color(0xFFFFB778) : Colors.grey,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tab.label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: isActive ? const Color(0xFFFFB778) : Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _NavItem {
  final String id;
  final String label;
  final IconData icon;
  final IconData activeIcon;

  const _NavItem({
    required this.id,
    required this.label,
    required this.icon,
    required this.activeIcon,
  });
}
