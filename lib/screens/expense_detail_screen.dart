import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/expense_provider.dart';
import '../utils/money.dart';
import '../widgets/category_icon.dart';
import '../widgets/delete_expense.dart';
import 'expense_form_screen.dart';

class ExpenseDetailScreen extends StatelessWidget {
  const ExpenseDetailScreen({super.key, required this.expenseId});

  final String expenseId;

  @override
  Widget build(BuildContext context) {
    final expense = context.watch<ExpenseProvider>().findById(expenseId);
    if (expense == null) return const Scaffold(); // deleted: the screen closes

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense'),
        actions: [
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ExpenseFormScreen(expense: expense),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Delete',
            icon: const Icon(Icons.delete_outline),
            onPressed: () {
              deleteWithUndo(context, expense);
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 16),
          Center(
            child: Hero(
              tag: expense.id,
              child: CategoryIcon(category: expense.category, size: 96),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            formatMoney(expense.amount),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.displaySmall,
          ),
          const SizedBox(height: 24),
          ListTile(
            leading: const Icon(Icons.category_outlined),
            title: const Text('Category'),
            subtitle: Text(expense.category.label),
          ),
          ListTile(
            leading: const Icon(Icons.event_outlined),
            title: const Text('Date'),
            subtitle: Text(DateFormat('EEEE d MMMM yyyy').format(expense.date)),
          ),
          ListTile(
            leading: const Icon(Icons.notes),
            title: const Text('Note'),
            subtitle: Text(expense.note.isEmpty ? 'No note' : expense.note),
          ),
        ],
      ),
    );
  }
}
