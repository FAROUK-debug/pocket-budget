import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/expense_provider.dart';
import 'message_view.dart';
import 'month_header.dart';

/// The month header, then the loading, error or empty state, or [child].
class MonthView extends StatelessWidget {
  const MonthView({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();

    return switch (provider.status) {
      LoadStatus.loading => const Center(child: CircularProgressIndicator()),
      LoadStatus.error => MessageView(
        icon: Icons.error_outline,
        title: 'Could not read your expenses',
        message: 'The data saved on this phone could not be opened.',
        action: FilledButton(
          onPressed: provider.load,
          child: const Text('Retry'),
        ),
      ),
      LoadStatus.ready => Column(
        children: [
          const MonthHeader(),
          Expanded(
            child: provider.monthExpenses.isEmpty
                ? const MessageView(
                    icon: Icons.receipt_long_outlined,
                    title: 'No expenses this month',
                    message: 'Add one from the Expenses tab to see it here.',
                  )
                : child,
          ),
        ],
      ),
    };
  }
}
