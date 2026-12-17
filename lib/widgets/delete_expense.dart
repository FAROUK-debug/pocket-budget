import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/expense.dart';
import '../providers/expense_provider.dart';

/// Deletes the expense and shows a message with an "Undo" button.
Future<void> deleteWithUndo(BuildContext context, Expense expense) async {
  // Read before the await: the widget may be gone after it.
  final provider = context.read<ExpenseProvider>();
  final messenger = ScaffoldMessenger.of(context);

  final deleted = await provider.delete(expense.id);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    deleted
        ? SnackBar(
            content: const Text('Expense deleted'),
            persist: false, // close by itself even with an action
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () => provider.save(expense),
            ),
          )
        : const SnackBar(
            content: Text('Could not delete the expense. Try again.'),
          ),
  );
}
