import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  double? _today;
  double? _week;
  double? _month;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final fs = context.read<AppState>().firestoreService!;
    final now = DateTime.now();
    final startOfToday = DateTime(now.year, now.month, now.day);
    final startOfWeek = startOfToday.subtract(Duration(days: now.weekday - 1));
    final startOfMonth = DateTime(now.year, now.month, 1);

    final today = await fs.totalSalesBetween(startOfToday, now);
    final week = await fs.totalSalesBetween(startOfWeek, now);
    final month = await fs.totalSalesBetween(startOfMonth, now);

    if (mounted) {
      setState(() {
        _today = today;
        _week = week;
        _month = month;
      });
    }
  }

  Widget _statCard(String label, double? value) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 4),
            Text(
              value == null ? '...' : 'Rs. ${value.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          _statCard('Today', _today),
          _statCard('This Week', _week),
          _statCard('This Month', _month),
        ],
      ),
    );
  }
}
