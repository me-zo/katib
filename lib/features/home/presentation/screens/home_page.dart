import 'package:katib/app/localization/resources.dart';
import 'package:katib/features/contacts/presentation/screens/contacts_page.dart';
import 'package:katib/features/contract/presentation/contract_provider.dart';
import 'package:katib/features/contract/presentation/screens/contract_list_page.dart';
import 'package:katib/features/payments/presentation/screens/payments_history_page.dart';
import 'package:katib/features/settings/presentation/settings_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  static const String routeName = '/home';

  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) context.read<ContractProvider>().loadContracts();
    });
  }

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
                leading: const Icon(Icons.description_outlined),
                title: Text(
                  resources?.translate('contract.list.title') ?? 'Contracts',
                ),
                subtitle: Text(
                  resources?.translate('home.drawer.contracts') ??
                      'Create and review agreements',
                ),
                onTap: () => _open(context, ContractListPage.routeName),
              ),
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
                leading: const Icon(Icons.receipt_long_outlined),
                title: Text(
                  resources?.translate('payments.history.title') ??
                      'Transaction History',
                ),
                subtitle: Text(
                  resources?.translate('home.drawer.history') ??
                      'Review recorded payments',
                ),
                onTap: () => _open(context, PaymentsHistoryPage.routeName),
              ),
              ListTile(
                leading: const Icon(Icons.settings_outlined),
                title: Text(
                  resources?.translate('settings.title') ?? 'Settings',
                ),
                subtitle: Text(
                  resources?.translate('home.drawer.settings') ??
                      'Language and appearance',
                ),
                onTap: () => _open(context, SettingsPage.routeName),
              ),
            ],
          ),
        ),
      ),
      body: Consumer<ContractProvider>(
        builder: (context, contracts, _) {
          final all = contracts.contracts;
          final active = all
              .where((contract) => contract.status == 'active')
              .length;
          final overdue = all
              .where((contract) => contract.status == 'overdue')
              .length;
          final settled = all
              .where((contract) => contract.status == 'settled')
              .length;
          final draft = all
              .where((contract) => contract.status == 'draft')
              .length;
          return RefreshIndicator(
            onRefresh: contracts.loadContracts,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 900 ? 4 : 2;
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _ContractsOverviewCard(
                      total: all.length,
                      active: active,
                      overdue: overdue,
                      settled: settled,
                      draft: draft,
                      resources: resources,
                    ),
                    const SizedBox(height: 16),
                    GridView.count(
                      crossAxisCount: columns,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: constraints.maxWidth >= 900
                          ? 1.15
                          : 1.3,
                      children: [
                        _FeatureCard(
                          icon: Icons.description_outlined,
                          title:
                              resources?.translate('contract.list.title') ??
                              'Contracts',
                          description:
                              resources?.translate('home.card.contracts') ??
                              'Create and review agreements',
                          onTap: () =>
                              _open(context, ContractListPage.routeName),
                        ),
                        _FeatureCard(
                          icon: Icons.people_outline,
                          title:
                              resources?.translate('contacts.title') ??
                              'Contacts',
                          description:
                              resources?.translate('contacts.subtitle') ??
                              'Lenders and borrowers',
                          onTap: () => _open(context, ContactsPage.routeName),
                        ),
                        _FeatureCard(
                          icon: Icons.receipt_long_outlined,
                          title:
                              resources?.translate('payments.history.title') ??
                              'Transaction History',
                          description:
                              resources?.translate('home.card.history') ??
                              'Review recorded payments',
                          onTap: () =>
                              _open(context, PaymentsHistoryPage.routeName),
                        ),
                        _FeatureCard(
                          icon: Icons.settings_outlined,
                          title:
                              resources?.translate('settings.title') ??
                              'Settings',
                          description:
                              resources?.translate('home.drawer.settings') ??
                              'Language and appearance',
                          onTap: () => _open(context, SettingsPage.routeName),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }

  Future<void> _open(BuildContext context, String routeName) async {
    final contractProvider = context.read<ContractProvider>();
    Scaffold.maybeOf(context)?.closeDrawer();
    await Navigator.of(context).pushNamed(routeName);
    if (mounted && routeName == ContractListPage.routeName) {
      contractProvider.loadContracts();
    }
  }
}

class _ContractsOverviewCard extends StatelessWidget {
  final int total;
  final int active;
  final int overdue;
  final int settled;
  final int draft;
  final Resources? resources;

  const _ContractsOverviewCard({
    required this.total,
    required this.active,
    required this.overdue,
    required this.settled,
    required this.draft,
    required this.resources,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    String label(String key, String fallback) =>
        resources?.translate(key) ?? fallback;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label('home.overview.title', 'Contract overview'),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        label(
                          'home.overview.subtitle',
                          'Your agreements at a glance',
                        ),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '$total',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      label('home.stats.total', 'Total contracts'),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const Divider(height: 22),
            Row(
              children: [
                _OverviewStat(
                  label: label('contract.status.active', 'Active'),
                  count: active,
                  color: Colors.green,
                ),
                _OverviewStat(
                  label: label('contract.status.overdue', 'Overdue'),
                  count: overdue,
                  color: Colors.red,
                ),
                _OverviewStat(
                  label: label('contract.status.settled', 'Settled'),
                  count: settled,
                  color: colorScheme.primary,
                ),
                _OverviewStat(
                  label: label('contract.status.draft', 'Draft'),
                  count: draft,
                  color: colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _OverviewStat extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _OverviewStat({
    required this.label,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$count',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: color, fontWeight: FontWeight.bold),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 28, color: theme.colorScheme.primary),
              const SizedBox(height: 10),
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
