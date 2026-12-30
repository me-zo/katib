import 'package:katib/app/localization/resources.dart';
import 'package:katib/core/fixtures/language_codes.dart';
import 'package:katib/core/fixtures/theme_codes.dart';
import 'package:katib/data/shared_preferences/settings_notifier.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class SettingsPage extends StatelessWidget {
  static const String routeName = '/settings';

  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final resources = Resources.of(context);
    final settings = context.watch<SettingsNotifier>();

    return Scaffold(
      appBar: AppBar(
        title: Text(resources?.translate('settings.title') ?? 'Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            resources?.translate('settings.language') ?? 'Language',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(
                value: LanguageCodes.english,
                label: Text(
                  resources?.translate('settings.language.en') ?? 'English',
                ),
              ),
              ButtonSegment(
                value: LanguageCodes.arabic,
                label: Text(
                  resources?.translate('settings.language.ar') ?? 'Arabic',
                ),
              ),
            ],
            selected: {settings.getLocale.languageCode},
            onSelectionChanged: (selection) =>
                settings.setLocale(selection.first),
          ),
          const SizedBox(height: 28),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(resources?.translate('settings.theme') ?? 'Theme'),
            subtitle: Text(
              resources?.translate(
                    settings.getThemeName == ThemeCodes.dark
                        ? 'settings.theme.dark'
                        : 'settings.theme.light',
                  ) ??
                  'Light',
            ),
            value: settings.getThemeName == ThemeCodes.dark,
            onChanged: (isDark) =>
                settings.setTheme(isDark ? ThemeCodes.dark : ThemeCodes.light),
          ),
        ],
      ),
    );
  }
}
