import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'providers/expense_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/home_screen.dart';
import 'services/storage_service.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = StorageService();
  final settings = SettingsProvider(storage);
  await settings.load(); // before runApp, so the app opens in the right theme

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider(create: (_) => ExpenseProvider(storage)..load()),
      ],
      child: const PocketBudgetApp(),
    ),
  );
}

class PocketBudgetApp extends StatelessWidget {
  const PocketBudgetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PocketBudget',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: context.watch<SettingsProvider>().themeMode,
      home: const HomeScreen(),
    );
  }
}
