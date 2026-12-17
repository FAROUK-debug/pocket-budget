import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/expense.dart';

/// The only class that knows the data is kept in shared_preferences.
class StorageService {
  static const _expensesKey = 'expenses';
  static const _budgetKey = 'budget';
  static const _themeKey = 'theme';

  /// Throws if the saved data cannot be read.
  Future<List<Expense>> loadExpenses() async {
    final prefs = await SharedPreferences.getInstance();
    final text = prefs.getString(_expensesKey);
    if (text == null) return [];
    final list = jsonDecode(text) as List;
    return [for (final item in list) Expense.fromJson(item)];
  }

  Future<bool> saveExpenses(List<Expense> expenses) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.setString(_expensesKey, jsonEncode(expenses));
  }

  Future<int?> loadBudget() async =>
      (await SharedPreferences.getInstance()).getInt(_budgetKey);

  Future<void> saveBudget(int? budget) async {
    final prefs = await SharedPreferences.getInstance();
    if (budget == null) {
      await prefs.remove(_budgetKey);
    } else {
      await prefs.setInt(_budgetKey, budget);
    }
  }

  Future<String?> loadTheme() async =>
      (await SharedPreferences.getInstance()).getString(_themeKey);

  Future<void> saveTheme(String theme) async =>
      (await SharedPreferences.getInstance()).setString(_themeKey, theme);
}
