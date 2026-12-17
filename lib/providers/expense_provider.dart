import 'package:flutter/foundation.dart';

import '../models/expense.dart';
import '../models/expense_category.dart';
import '../services/storage_service.dart';

enum LoadStatus { loading, ready, error }

/// Holds all the expenses and the month shown on the screen.
class ExpenseProvider extends ChangeNotifier {
  /// [now] can be replaced in the tests to fix the date.
  ExpenseProvider(this._storage, {this.now = DateTime.now}) {
    _month = DateTime(now().year, now().month);
  }

  final StorageService _storage;
  final DateTime Function() now;

  LoadStatus _status = LoadStatus.loading;
  List<Expense> _expenses = [];
  late DateTime _month;

  LoadStatus get status => _status;
  DateTime get month => _month;

  Future<void> load() async {
    _status = LoadStatus.loading;
    notifyListeners();
    try {
      _expenses = await _storage.loadExpenses();
      _status = LoadStatus.ready;
    } catch (e) {
      debugPrint('Could not load the expenses: $e');
      _status = LoadStatus.error;
    }
    notifyListeners();
  }

  // ---- What the screens display ----

  /// The expenses of the month, newest first.
  List<Expense> get monthExpenses {
    final list = _expenses
        .where(
          (e) => e.date.year == _month.year && e.date.month == _month.month,
        )
        .toList();
    list.sort((a, b) {
      final byDate = b.date.compareTo(a.date);
      return byDate != 0 ? byDate : b.id.compareTo(a.id);
    });
    return list;
  }

  int get monthTotal => monthExpenses.fold(0, (sum, e) => sum + e.amount);

  Map<DateTime, List<Expense>> get expensesByDay {
    final days = <DateTime, List<Expense>>{};
    for (final expense in monthExpenses) {
      days.putIfAbsent(expense.date, () => []).add(expense);
    }
    return days;
  }

  /// Total per category, biggest first.
  List<MapEntry<ExpenseCategory, int>> get totalsByCategory {
    final totals = <ExpenseCategory, int>{};
    for (final expense in monthExpenses) {
      totals[expense.category] =
          (totals[expense.category] ?? 0) + expense.amount;
    }
    return totals.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
  }

  /// Null when the expense has been deleted.
  Expense? findById(String id) {
    for (final expense in _expenses) {
      if (expense.id == id) return expense;
    }
    return null;
  }

  // ---- Change the month ----

  bool get canGoNext => _month.isBefore(DateTime(now().year, now().month));

  void previousMonth() => _showMonth(DateTime(_month.year, _month.month - 1));

  void nextMonth() {
    if (canGoNext) _showMonth(DateTime(_month.year, _month.month + 1));
  }

  void _showMonth(DateTime month) {
    _month = month;
    notifyListeners();
  }

  // ---- Add, edit, delete: they return false if saving failed ----

  /// Adds the expense, or replaces the one with the same id.
  Future<bool> save(Expense expense) {
    _month = DateTime(expense.date.year, expense.date.month);
    return _update([
      for (final e in _expenses)
        if (e.id != expense.id) e,
      expense,
    ]);
  }

  Future<bool> delete(String id) =>
      _update(_expenses.where((e) => e.id != id).toList());

  /// Shows the new list at once, and goes back if it cannot be saved.
  Future<bool> _update(List<Expense> expenses) async {
    final previous = _expenses;
    _expenses = expenses;
    notifyListeners();
    var saved = false;
    try {
      saved = await _storage.saveExpenses(expenses);
    } catch (e) {
      debugPrint('Could not save the expenses: $e');
    }
    if (!saved) {
      _expenses = previous;
      notifyListeners();
    }
    return saved;
  }
}
