import 'package:katib/app/localization/resources.dart';
import 'package:katib/features/contacts/presentation/screens/contacts_page.dart';
import 'package:katib/features/contract/presentation/screens/contract_list_page.dart';
import 'package:katib/features/settings/presentation/settings_page.dart';
import 'package:material_ui/material_ui.dart';

class HomePage extends StatelessWidget {
  static const String routeName = '/home';

  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final resources = Resources.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(resources?.translate('home.title') ?? 'Dashboard'),
      ),
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                child: Text(
                  resources?.translate('app.title') ?? 'Katib',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.people_outline),
                title: Text(
                  resources?.translate('contacts.title') ?? 'Contacts',
                ),
                subtitle: Text(
                  resources?.translate('contacts.subtitle') ??
                      'Lenders and borrowers',
                ),
                onTap: () => _open(context, ContactsPage.routeName),
              ),
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: Text(
                  resources?.translate('contract.list.title') ?? 'Contracts',
                ),
                onTap: () => _open(context, ContractListPage.routeName),
              ),
              ListTile(
                leading: const Icon(Icons.settings_outlined),
                title: Text(
                  resources?.translate('settings.title') ?? 'Settings',
                ),
                onTap: () => _open(context, SettingsPage.routeName),
              ),
            ],
          ),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.dashboard_outlined,
                size: 64,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                resources?.translate('home.dashboard.comingSoon') ??
                    'Your dashboard is coming soon.',
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _open(BuildContext context, String routeName) {
    Navigator.of(context).pop();
    Navigator.of(context).pushNamed(routeName);
  }
}
