import 'package:material_ui/material_ui.dart';

/// The fixed list of categories, each with its icon and its chart colours.
enum ExpenseCategory {
  food('Food', Icons.restaurant, Color(0xFF257DE0), Color(0xFF338CED)),
  transport(
    'Transport',
    Icons.directions_bus,
    Color(0xFFF47230),
    Color(0xFFE76624),
  ),
  leisure(
    'Leisure',
    Icons.sports_esports,
    Color(0xFF00B894),
    Color(0xFF00A888),
  ),
  study('Study', Icons.school, Color(0xFFF2A600), Color(0xFFD28E05)),
  health('Health', Icons.favorite, Color(0xFFEE7FAC), Color(0xFFE24D8B)),
  home('Home', Icons.home, Color(0xFF008A17), Color(0xFF0AAC23)),
  other('Other', Icons.more_horiz, Color(0xFF7A7A7A), Color(0xFF9C9C9C));

  const ExpenseCategory(this.label, this.icon, this._light, this._dark);

  final String label;
  final IconData icon;
  final Color _light;
  final Color _dark;

  Color color(Brightness brightness) =>
      brightness == Brightness.light ? _light : _dark;
}
