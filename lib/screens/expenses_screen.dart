import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/expense.dart';
import '../providers/expense_provider.dart';
import '../utils/money.dart';
import '../widgets/expense_tile.dart';
import '../widgets/month_view.dart';

/// Tab 1: the expenses of the month, grouped by day.
class ExpensesScreen extends StatelessWidget {
  const ExpensesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final days = context
        .watch<ExpenseProvider>()
        .expensesByDay
        .entries
        .toList();

    return MonthView(
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 8, bottom: 96), // room for the FAB
        itemCount: days.length,
        itemBuilder: (_, index) =>
            _DaySection(day: days[index].key, expenses: days[index].value),
      ),
    );
  }
}

class _DaySection extends StatelessWidget {
  const _DaySection({required this.day, required this.expenses});

  final DateTime day;
  final List<Expense> expenses;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleSmall;
    final total = expenses.fold(0, (sum, e) => sum + e.amount);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  DateFormat('EEEE d MMMM').format(day),
                  style: style,
                ),
              ),
              Text(formatMoney(total), style: style),
            ],
          ),
        ),
        for (final expense in expenses) ExpenseTile(expense: expense),
      ],
    );
  }
}
