import 'expense_category.dart';

class Expense {
  const Expense({
    required this.id,
    required this.amount,
    required this.category,
    required this.date,
    this.note = '',
  });

  final String id;

  /// In millimes (1 DT = 1000 millimes): an int has no rounding errors.
  final int amount;
  final ExpenseCategory category;

  /// The day of the expense, without a time.
  final DateTime date;
  final String note;

  factory Expense.fromJson(Map<String, dynamic> json) => Expense(
    id: json['id'] as String,
    amount: json['amount'] as int,
    category: ExpenseCategory.values.byName(json['category'] as String),
    date: DateTime.parse(json['date'] as String),
    note: json['note'] as String,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'amount': amount,
    'category': category.name,
    'date': date.toIso8601String().substring(0, 10),
    'note': note,
  };
}
