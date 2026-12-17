import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/settings_provider.dart';
import '../utils/money.dart';

/// Tab 3: the monthly budget and the theme.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final budget = settings.budget;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.savings_outlined),
            title: const Text('Monthly budget'),
            subtitle: Text(
              budget == null ? 'Not set, tap to add one' : formatMoney(budget),
            ),
            trailing: budget == null
                ? null
                : IconButton(
                    tooltip: 'Remove the budget',
                    icon: const Icon(Icons.close),
                    onPressed: () => settings.setBudget(null),
                  ),
            onTap: () => showDialog<void>(
              context: context,
              builder: (_) => _BudgetDialog(budget: budget),
            ),
          ),
          const ListTile(
            leading: Icon(Icons.brightness_6_outlined),
            title: Text('Theme'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(value: ThemeMode.system, label: Text('System')),
                ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
              ],
              selected: {settings.themeMode},
              onSelectionChanged: (modes) => settings.setThemeMode(modes.first),
            ),
          ),
        ],
      ),
    );
  }
}

class _BudgetDialog extends StatefulWidget {
  const _BudgetDialog({required this.budget});

  final int? budget;

  @override
  State<_BudgetDialog> createState() => _BudgetDialogState();
}

class _BudgetDialogState extends State<_BudgetDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();

  @override
  void initState() {
    super.initState();
    final budget = widget.budget;
    if (budget != null) _amount.text = (budget / 1000).toStringAsFixed(3);
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    context.read<SettingsProvider>().setBudget(parseMoney(_amount.text));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Monthly budget'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _amount,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Amount',
            suffixText: 'DT',
          ),
          validator: validateMoney,
          onFieldSubmitted: (_) => _save(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save budget')),
      ],
    );
  }
}
