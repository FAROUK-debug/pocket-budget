import 'package:material_ui/material_ui.dart';

import '../models/expense_category.dart';

/// The category icon on a coloured circle. [solid] shows the exact chart colour.
class CategoryIcon extends StatelessWidget {
  const CategoryIcon({
    super.key,
    required this.category,
    this.size = 44,
    this.solid = false,
  });

  final ExpenseCategory category;
  final double size;
  final bool solid;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = category.color(scheme.brightness);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: solid ? color : color.withValues(alpha: 0.22),
      ),
      child: Icon(
        category.icon,
        size: size * 0.5,
        color: solid ? Colors.black : scheme.onSurface,
      ),
    );
  }
}
