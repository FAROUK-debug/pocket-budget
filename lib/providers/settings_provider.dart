import 'package:material_ui/material_ui.dart';

import '../services/storage_service.dart';

/// Holds the theme and the monthly budget.
class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._storage);

  final StorageService _storage;

  ThemeMode _themeMode = ThemeMode.system;
  int? _budget;

  ThemeMode get themeMode => _themeMode;

  /// In millimes, or null when there is no budget.
  int? get budget => _budget;

  Future<void> load() async {
    _themeMode =
        ThemeMode.values.asNameMap()[await _storage.loadTheme()] ??
        ThemeMode.system;
    _budget = await _storage.loadBudget();
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await _storage.saveTheme(mode.name);
  }

  Future<void> setBudget(int? budget) async {
    _budget = budget;
    notifyListeners();
    await _storage.saveBudget(budget);
  }
}
