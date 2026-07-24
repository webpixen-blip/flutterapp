import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import 'pos_screen.dart';
import 'inventory_screen.dart';
import 'staff_screen.dart';
import 'reports_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final isManager = appState.isOwnerOrManager;

    final tabs = [
      const PosScreen(),
      const InventoryScreen(),
      if (isManager) const StaffScreen(),
      if (isManager) const ReportsScreen(),
    ];

    final destinations = [
      const NavigationDestination(icon: Icon(Icons.point_of_sale), label: 'Sell'),
      const NavigationDestination(icon: Icon(Icons.inventory_2), label: 'Inventory'),
      if (isManager) const NavigationDestination(icon: Icon(Icons.people), label: 'Staff'),
      if (isManager) const NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Reports'),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('POS · ${appState.role ?? ''}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => appState.signOut(),
          ),
        ],
      ),
      body: IndexedStack(index: _index, children: tabs),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: destinations,
      ),
    );
  }
}
