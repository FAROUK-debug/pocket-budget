import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_budget/models/budget_status.dart';
import 'package:pocket_budget/models/expense.dart';
import 'package:pocket_budget/models/expense_category.dart';
import 'package:pocket_budget/providers/expense_provider.dart';
import 'package:pocket_budget/services/storage_service.dart';
import 'package:pocket_budget/utils/money.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A storage that is full: nothing can be saved.
class FullStorage extends StorageService {
  @override
  Future<bool> saveExpenses(List<Expense> expenses) async => false;
}

Expense expense(
  String id,
  int amount,
  DateTime date, [
  ExpenseCategory category = ExpenseCategory.food,
]) => Expense(id: id, amount: amount, category: category, date: date);

void main() {
  group('money', () {
    test('accepts a point or a comma', () {
      expect(parseMoney('12.5'), 12500);
      expect(parseMoney(' 12,500 '), 12500);
      expect(parseMoney('0.001'), 1);
    });

    test('refuses what is not a positive amount', () {
      for (final text in ['', 'abc', '0', '0.000', '-5', '1.2345', '1,2,3']) {
        expect(parseMoney(text), isNull, reason: '"$text"');
      }
    });

    test('shows three decimals', () {
      expect(formatMoney(1234500), '1,234.500 DT');
    });

    test('shows the share of the total', () {
      expect(formatShare(250, 1000), '25 %');
      expect(formatShare(1, 1000), '< 1 %');
    });
  });

  test('an expense is the same after toJson and fromJson', () {
    final before = Expense(
      id: '1',
      amount: 4500,
      category: ExpenseCategory.transport,
      date: DateTime(2026, 12, 5),
      note: 'Louage',
    );
    final after = Expense.fromJson(before.toJson());
    expect(after.toJson(), before.toJson());
    expect(after.date, before.date);
  });

  test('the budget warns from 80 % and is over after 100 %', () {
    BudgetLevel level(int spent) =>
        BudgetStatus(spent: spent, budget: 1000).level;
    expect(level(799), BudgetLevel.ok);
    expect(level(800), BudgetLevel.warning);
    expect(level(1000), BudgetLevel.warning);
    expect(level(1001), BudgetLevel.over);
  });

  group('ExpenseProvider', () {
    late ExpenseProvider provider;

    Future<ExpenseProvider> create([StorageService? storage]) async {
      final provider = ExpenseProvider(
        storage ?? StorageService(),
        now: () => DateTime(2026, 12, 17),
      );
      await provider.load();
      return provider;
    }

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      provider = await create();
    });

    test(
      'groups the month by day, newest first, and adds up the total',
      () async {
        await provider.save(expense('1', 1000, DateTime(2026, 12, 1)));
        await provider.save(expense('2', 2000, DateTime(2026, 12, 3)));
        await provider.save(expense('3', 3000, DateTime(2026, 12, 3)));

        expect(provider.monthTotal, 6000);
        expect(provider.expensesByDay.keys, [
          DateTime(2026, 12, 3),
          DateTime(2026, 12, 1),
        ]);
        expect(provider.monthExpenses.map((e) => e.id), ['3', '2', '1']);
      },
    );

    test('sorts the categories, biggest first', () async {
      final day = DateTime(2026, 12, 1);
      await provider.save(expense('1', 1000, day));
      await provider.save(expense('2', 5000, day, ExpenseCategory.study));
      await provider.save(expense('3', 1500, day));

      final totals = provider.totalsByCategory;
      expect(totals.map((e) => e.key), [
        ExpenseCategory.study,
        ExpenseCategory.food,
      ]);
      expect(totals.map((e) => e.value), [5000, 2500]);
    });

    test('moves from January to December, but not into the future', () async {
      expect(provider.canGoNext, isFalse);
      provider.nextMonth();
      expect(provider.month, DateTime(2026, 12));

      await provider.save(expense('1', 1000, DateTime(2026, 1, 31)));
      expect(provider.month, DateTime(2026, 1)); // shows the saved expense
      provider.previousMonth();
      expect(provider.month, DateTime(2025, 12));
      expect(provider.monthTotal, 0);
    });

    test('edits without creating a copy', () async {
      final day = DateTime(2026, 12, 1);
      await provider.save(expense('1', 1000, day));
      await provider.save(expense('1', 9000, day));
      expect(provider.monthExpenses, hasLength(1));
      expect(provider.monthTotal, 9000);
    });

    test('keeps the expenses after a restart', () async {
      await provider.save(expense('1', 1000, DateTime(2026, 12, 1)));
      await provider.save(expense('2', 2000, DateTime(2026, 12, 2)));
      await provider.delete('1');

      final restarted = await create();
      expect(restarted.monthExpenses.map((e) => e.id), ['2']);
    });

    test('goes back to the old list when saving fails', () async {
      final provider = await create(FullStorage());
      final saved = await provider.save(
        expense('1', 1000, DateTime(2026, 12, 1)),
      );
      expect(saved, isFalse);
      expect(provider.monthExpenses, isEmpty);
    });

    test('reports an error when the saved data is damaged', () async {
      SharedPreferences.setMockInitialValues({'expenses': 'not json'});
      expect((await create()).status, LoadStatus.error);
    });
  });
}
