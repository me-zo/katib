import 'package:flutter/material.dart';
import 'package:katib/core/fixtures/language_codes.dart';
import 'package:katib/core/fixtures/theme_codes.dart';
import 'package:katib/core/exports.dart';
import 'package:katib/data/shared_preferences/settings_notifier.dart';
import 'package:katib/features/contract/presentation/manager/contract_provider.dart';
import 'package:provider/provider.dart';

class SettingsPage extends StatelessWidget {
  static const String routeName = '/settings';

  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final resources = Resources.of(context);
    final settings = context.watch<SettingsNotifier>();
    final isDark = settings.getThemeName == ThemeCodes.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(resources?.translate('settings.title') ?? 'Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: Text(
                    resources?.translate('settings.theme') ?? 'Theme',
                  ),
                  subtitle: Text(
                    resources?.translate(
                          isDark
                              ? 'settings.theme.dark'
                              : 'settings.theme.light',
                        ) ??
                        (isDark ? 'Dark' : 'Light'),
                  ),
                  value: isDark,
                  onChanged: (value) => settings.setTheme(
                    value ? ThemeCodes.dark : ThemeCodes.light,
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.language),
                  title: Text(
                    resources?.translate('settings.language') ?? 'Language',
                  ),
                  trailing: DropdownButton<String>(
                    value: settings.getLocale.languageCode,
                    onChanged: (value) {
                      if (value != null) settings.setLocale(value);
                    },
                    items: [
                      DropdownMenuItem(
                        value: LanguageCodes.english,
                        child: Text(
                          resources?.translate('settings.language.english') ??
                              'English',
                        ),
                      ),
                      DropdownMenuItem(
                        value: LanguageCodes.arabic,
                        child: Text(
                          resources?.translate('settings.language.arabic') ??
                              'Arabic',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            resources?.translate('settings.data.title') ?? 'Data',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: Icon(
                Icons.delete_forever_outlined,
                color: Theme.of(context).colorScheme.error,
              ),
              title: Text(
                resources?.translate('settings.reset') ?? 'Reset database',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              subtitle: Text(
                resources?.translate('settings.reset.description') ??
                    'Permanently delete all saved contracts',
              ),
              onTap: () => _confirmDatabaseReset(context, resources),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDatabaseReset(
    BuildContext context,
    Resources? resources,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          resources?.translate('settings.reset.confirmTitle') ??
              'Reset database?',
        ),
        content: Text(
          resources?.translate('settings.reset.confirmMessage') ??
              'All saved contracts will be permanently deleted. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(resources?.translate('contract.cancel') ?? 'Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(resources?.translate('settings.reset') ?? 'Reset'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final success = await context.read<ContractProvider>().resetDatabase();
    if (!context.mounted) return;

    final message = success
        ? resources?.translate('settings.reset.success') ??
            'Database reset successfully'
        : resources?.translate('settings.reset.error') ??
            'Failed to reset database';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: success ? null : Theme.of(context).colorScheme.error,
      ),
    );
  }
}
