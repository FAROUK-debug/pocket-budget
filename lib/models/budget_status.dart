enum BudgetLevel { ok, warning, over }

/// Compares what was spent in a month with the monthly budget (in millimes).
class BudgetStatus {
  const BudgetStatus({required this.spent, required this.budget});

  final int spent;
  final int budget;

  double get ratio => spent / budget;
  int get remaining => budget - spent;

  BudgetLevel get level {
    if (spent > budget) return BudgetLevel.over;
    if (ratio >= 0.8) return BudgetLevel.warning;
    return BudgetLevel.ok;
  }
}
