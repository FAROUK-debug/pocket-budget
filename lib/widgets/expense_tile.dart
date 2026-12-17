import 'package:material_ui/material_ui.dart';

import '../models/expense.dart';
import '../screens/expense_detail_screen.dart';
import '../utils/money.dart';
import 'category_icon.dart';
import 'delete_expense.dart';

/// One expense of the list: tap to open it, swipe to delete it.
class ExpenseTile extends StatelessWidget {
  const ExpenseTile({super.key, required this.expense});

  final Expense expense;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hasNote = expense.note.isNotEmpty;

    return Dismissible(
      key: ValueKey(expense.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: scheme.errorContainer,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: Icon(Icons.delete_outline, color: scheme.onErrorContainer),
      ),
      onDismissed: (_) => deleteWithUndo(context, expense),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        leading: Hero(
          tag: expense.id,
          child: CategoryIcon(category: expense.category),
        ),
        title: Text(
          hasNote ? expense.note : expense.category.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: hasNote ? Text(expense.category.label) : null,
        trailing: Text(
          formatMoney(expense.amount),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ExpenseDetailScreen(expenseId: expense.id),
          ),
        ),
      ),
    );
  }
}
