import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/expense_provider.dart';
import '../utils/money.dart';
import '../widgets/category_icon.dart';
import '../widgets/category_pie_chart.dart';
import '../widgets/month_view.dart';

/// Tab 2: where the money went this month.
class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();
    final totals = provider.totalsByCategory;
    final monthTotal = provider.monthTotal;

    return MonthView(
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 24),
        children: [
          Center(child: CategoryPieChart(totals: Map.fromEntries(totals))),
          const SizedBox(height: 24),
          for (final entry in totals)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              leading: CategoryIcon(category: entry.key, solid: true),
              title: Text(entry.key.label),
              subtitle: Text(formatShare(entry.value, monthTotal)),
              trailing: Text(
                formatMoney(entry.value),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
        ],
      ),
    );
  }
}
