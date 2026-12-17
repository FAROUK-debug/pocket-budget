import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_budget/main.dart';
import 'package:pocket_budget/providers/expense_provider.dart';
import 'package:pocket_budget/providers/settings_provider.dart';
import 'package:pocket_budget/services/storage_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Starts the app with [saved] already in the phone storage.
Future<void> startApp(
  WidgetTester tester, [
  Map<String, Object> saved = const {},
]) async {
  SharedPreferences.setMockInitialValues(saved);
  final storage = StorageService();
  final settings = SettingsProvider(storage);
  await settings.load();
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider(create: (_) => ExpenseProvider(storage)..load()),
      ],
      child: const PocketBudgetApp(),
    ),
  );
  await tester.pumpAndSettle();
}

/// One expense of 85 DT, today.
String savedExpenses() => jsonEncode([
  {
    'id': '1',
    'amount': 85000,
    'category': 'study',
    'date': DateTime.now().toIso8601String().substring(0, 10),
    'note': 'Books',
  },
]);

void main() {
  testWidgets('add an expense, after a refused amount', (tester) async {
    await startApp(tester);
    expect(find.text('No expenses this month'), findsOneWidget);

    await tester.tap(find.text('Add expense'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '0');
    await tester.ensureVisible(find.text('Save expense'));
    await tester.tap(find.text('Save expense'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Enter a positive amount'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, '12,5');
    await tester.tap(find.text('Transport'));
    await tester.ensureVisible(find.text('Save expense'));
    await tester.tap(find.text('Save expense'));
    await tester.pumpAndSettle();
    expect(find.text('Transport'), findsOneWidget);
    expect(find.text('12.500 DT'), findsNWidgets(3)); // month, day, expense
  });

  testWidgets('delete from the detail screen, then undo', (tester) async {
    await startApp(tester, {'expenses': savedExpenses()});
    await tester.tap(find.text('Books'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Books'), findsNothing);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Books'), findsOneWidget);
  });

  testWidgets('swipe to delete, then undo', (tester) async {
    await startApp(tester, {'expenses': savedExpenses()});
    await tester.drag(find.text('Books'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.text('No expenses this month'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Books'), findsOneWidget);
  });

  testWidgets('warn when 80 % of the budget is spent', (tester) async {
    await startApp(tester, {'expenses': savedExpenses(), 'budget': 100000});
    expect(
      find.text('85 % of the budget spent, 15.000 DT left'),
      findsOneWidget,
    );
  });

  testWidgets('show the summary in dark mode', (tester) async {
    await startApp(tester, {'expenses': savedExpenses(), 'theme': 'dark'});
    await tester.tap(find.text('Summary'));
    await tester.pumpAndSettle();
    expect(find.text('100 %'), findsOneWidget);
    expect(
      Theme.of(tester.element(find.text('100 %'))).brightness,
      Brightness.dark,
    );
  });

  testWidgets('show an error and a Retry button', (tester) async {
    await startApp(tester, {'expenses': 'not json'});
    expect(find.text('Could not read your expenses'), findsOneWidget);
    expect(find.text('Add expense'), findsNothing); // would erase the old data

    SharedPreferences.setMockInitialValues({'expenses': savedExpenses()});
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Books'), findsOneWidget);
  });
}
