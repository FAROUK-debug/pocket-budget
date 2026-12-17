import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/expense_provider.dart';
import 'expense_form_screen.dart';
import 'expenses_screen.dart';
import 'settings_screen.dart';
import 'summary_screen.dart';

/// The bottom navigation bar and its three tabs.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final status = context.select((ExpenseProvider p) => p.status);

    return Scaffold(
      body: switch (_tab) {
        0 => const ExpensesScreen(),
        1 => const SummaryScreen(),
        _ => const SettingsScreen(),
      },
      floatingActionButton: _tab == 0 && status == LoadStatus.ready
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ExpenseFormScreen()),
              ),
              icon: const Icon(Icons.add),
              label: const Text('Add expense'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Expenses',
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline),
            selectedIcon: Icon(Icons.pie_chart),
            label: 'Summary',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
