import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/budget_status.dart';
import '../providers/expense_provider.dart';
import '../providers/settings_provider.dart';
import '../theme.dart';
import '../utils/money.dart';

/// The blue header: month, total spent and budget.
class MonthHeader extends StatelessWidget {
  const MonthHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();
    final budget = context.watch<SettingsProvider>().budget;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light, // white status bar icons on the blue
      child: Material(
        color: isDark ? nightBlue : doorBlue,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 20),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Previous month',
                      color: Colors.white,
                      onPressed: provider.previousMonth,
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Expanded(
                      child: Text(
                        DateFormat('MMMM yyyy').format(provider.month),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Next month',
                      color: Colors.white,
                      disabledColor: Colors.white38,
                      onPressed: provider.canGoNext ? provider.nextMonth : null,
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
                FittedBox(
                  child: Text(
                    formatMoney(provider.monthTotal),
                    style: theme.textTheme.displayMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (budget != null)
                  _BudgetBar(
                    BudgetStatus(spent: provider.monthTotal, budget: budget),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BudgetBar extends StatelessWidget {
  const _BudgetBar(this.status);

  final BudgetStatus status;

  @override
  Widget build(BuildContext context) {
    final percent = (status.ratio * 100).floor();
    final (icon, color, text) = switch (status.level) {
      BudgetLevel.ok => (
        Icons.savings_outlined,
        Colors.white,
        '${formatMoney(status.remaining)} left',
      ),
      BudgetLevel.warning => (
        Icons.warning_amber,
        const Color(0xFFFFC94D),
        '$percent % of the budget spent, ${formatMoney(status.remaining)} left',
      ),
      BudgetLevel.over => (
        Icons.error_outline,
        const Color(0xFFFFB4AB),
        'Over budget by ${formatMoney(-status.remaining)}',
      ),
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 16, 8, 0),
      child: Column(
        children: [
          TweenAnimationBuilder(
            tween: Tween(begin: 0.0, end: status.ratio.clamp(0.0, 1.0)),
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOut,
            builder: (_, value, _) => LinearProgressIndicator(
              value: value,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
              color: color,
              backgroundColor: Colors.white24,
              semanticsLabel: 'Budget spent',
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(text, style: TextStyle(color: color)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
