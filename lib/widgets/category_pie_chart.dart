import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../models/expense_category.dart';

/// A ring with one arc per category. The list under it gives the amounts.
class CategoryPieChart extends StatelessWidget {
  const CategoryPieChart({super.key, required this.totals});

  final Map<ExpenseCategory, int> totals;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Pie chart of the expenses by category',
      child: TweenAnimationBuilder(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        builder: (context, progress, _) => CustomPaint(
          size: const Size.square(200),
          painter: _PiePainter(totals, progress, Theme.of(context).brightness),
        ),
      ),
    );
  }
}

class _PiePainter extends CustomPainter {
  _PiePainter(this.totals, this.progress, this.brightness);

  final Map<ExpenseCategory, int> totals;

  /// From 0 (nothing drawn) to 1 (full circle).
  final double progress;
  final Brightness brightness;

  @override
  void paint(Canvas canvas, Size size) {
    const thickness = 40.0;
    final radius = (size.width - thickness) / 2;
    final circle = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: radius,
    );
    final total = totals.values.fold(0, (sum, value) => sum + value);
    final gap = totals.length > 1 ? 2 / radius : 0.0; // 2 pixels, in radians
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = thickness;

    var start = -pi / 2; // 12 o'clock
    // Always in the order of the enum, chosen so neighbours are easy to tell apart.
    for (final category in ExpenseCategory.values) {
      final value = totals[category];
      if (value == null) continue;
      final sweep = value / total * 2 * pi * progress;
      paint.color = category.color(brightness);
      canvas.drawArc(circle, start, max(sweep - gap, 0.005), false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_PiePainter old) =>
      old.progress != progress ||
      old.totals != totals ||
      old.brightness != brightness;
}
