import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  final List<Map<String, String>> _currencies = const [
    {'symbol': '₹', 'name': 'INR - Indian Rupee (₹)'},
    {'symbol': '\$', 'name': 'USD - US Dollar (\$)'},
    {'symbol': '€', 'name': 'EUR - Euro (€)'},
    {'symbol': '£', 'name': 'GBP - British Pound (£)'},
    {'symbol': '¥', 'name': 'JPY - Japanese Yen (¥)'},
    {'symbol': '৳', 'name': 'BDT - Bangladeshi Taka (৳)'},
    {'symbol': '₱', 'name': 'PHP - Philippine Peso (₱)'},
    {'symbol': 'R\$',  'name': 'BRL - Brazilian Real (R\$)'},
  ];

  void _confirmClearData(BuildContext context, ExpenseProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear All Local Data?'),
        content: const Text(
          'This will permanently delete all expenses, income, categories, and savings goals stored on this device. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final scaffoldMessenger = ScaffoldMessenger.of(context);
              final navigator = Navigator.of(ctx);
              await provider.clearAllAppData();
              navigator.pop();
              scaffoldMessenger.showSnackBar(
                const SnackBar(content: Text('All local app data cleared.')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Clear Data', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = Provider.of<ExpenseProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings & Preferences'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18.0),
        children: [
          // Local Storage Notice Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF3B82F6).withAlpha(20),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF3B82F6).withAlpha(60)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.phonelink_lock_rounded,
                  color: Color(0xFF3B82F6),
                  size: 28,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '100% Offline & Private Storage',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF3B82F6),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'All statements and data remain strictly on your phone. Uninstalling this app will remove all saved data.',
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.colorScheme.onSurface.withAlpha(180),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Currency Section
          Text(
            'Currency Symbol',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface.withAlpha(180),
            ),
          ),
          const SizedBox(height: 8),

          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: provider.currencySymbol,
                  isExpanded: true,
                  items: _currencies.map((c) {
                    return DropdownMenuItem(
                      value: c['symbol'],
                      child: Text(
                        c['name']!,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      provider.setCurrencySymbol(val);
                    }
                  },
                ),
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Theme Mode Section
          Text(
            'App Appearance',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface.withAlpha(180),
            ),
          ),
          const SizedBox(height: 8),

          Card(
            child: Column(
              children: [
                ListTile(
                  title: const Text('System Default'),
                  leading: const Icon(Icons.brightness_auto_rounded),
                  trailing: provider.themeMode == ThemeMode.system
                      ? Icon(Icons.check_circle_rounded, color: theme.colorScheme.primary)
                      : null,
                  onTap: () => provider.setThemeMode(ThemeMode.system),
                ),
                const Divider(height: 1),
                ListTile(
                  title: const Text('Light Theme'),
                  leading: const Icon(Icons.light_mode_rounded),
                  trailing: provider.themeMode == ThemeMode.light
                      ? Icon(Icons.check_circle_rounded, color: theme.colorScheme.primary)
                      : null,
                  onTap: () => provider.setThemeMode(ThemeMode.light),
                ),
                const Divider(height: 1),
                ListTile(
                  title: const Text('Dark Theme'),
                  leading: const Icon(Icons.dark_mode_rounded),
                  trailing: provider.themeMode == ThemeMode.dark
                      ? Icon(Icons.check_circle_rounded, color: theme.colorScheme.primary)
                      : null,
                  onTap: () => provider.setThemeMode(ThemeMode.dark),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Data Management Section
          Text(
            'Data Management',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface.withAlpha(180),
            ),
          ),
          const SizedBox(height: 8),

          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.delete_forever_rounded, color: Colors.red),
                  title: const Text('Clear All App Data', style: TextStyle(color: Colors.red)),
                  subtitle: const Text('Permanently wipe all records from device'),
                  onTap: () => _confirmClearData(context, provider),
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // About Section
          Center(
            child: Column(
              children: [
                const Icon(
                  Icons.account_balance_wallet_rounded,
                  size: 36,
                  color: Colors.indigo,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Smart Expense Tracker v1.0.0',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  'Ready for Google Play Store Publishing',
                  style: TextStyle(
                    fontSize: 12,
                    color: theme.colorScheme.onSurface.withAlpha(140),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }
}
