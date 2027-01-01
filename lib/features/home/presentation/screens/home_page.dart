import 'package:katib/app/localization/resources.dart';
import 'package:katib/core/common/widgets/material_card.dart';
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
                    MaterialCard(
                      padding: const EdgeInsets.all(18),
                      borderRadius: BorderRadius.circular(12),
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
                                      resources?.translate(
                                            'home.overview.title',
                                          ) ??
                                          'Contract overview',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      resources?.translate(
                                            'home.overview.subtitle',
                                          ) ??
                                          'Your agreements at a glance',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurfaceVariant,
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
                                    '${all.length}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineMedium
                                        ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary,
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                  Text(
                                    resources?.translate('home.stats.total') ??
                                        'Total contracts',
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurfaceVariant,
                                        ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const Divider(height: 22),
                          Row(
                            children: [
                              Expanded(
                                child: _OverviewStat(
                                  label:
                                      resources?.translate(
                                        'contract.status.active',
                                      ) ??
                                      'Active',
                                  count: active,
                                  color: Colors.green,
                                ),
                              ),
                              Expanded(
                                child: _OverviewStat(
                                  label:
                                      resources?.translate(
                                        'contract.status.overdue',
                                      ) ??
                                      'Overdue',
                                  count: overdue,
                                  color: Colors.red,
                                ),
                              ),
                              Expanded(
                                child: _OverviewStat(
                                  label:
                                      resources?.translate(
                                        'contract.status.settled',
                                      ) ??
                                      'Settled',
                                  count: settled,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ),
                              Expanded(
                                child: _OverviewStat(
                                  label:
                                      resources?.translate(
                                        'contract.status.draft',
                                      ) ??
                                      'Draft',
                                  count: draft,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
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
                        MaterialCard(
                          clipBehavior: Clip.antiAlias,
                          borderRadius: BorderRadius.circular(12),
                          padding: const EdgeInsets.all(14),
                          onTap: () =>
                              _open(context, ContractListPage.routeName),
                          child: _featureContent(
                            context,
                            Icons.description_outlined,
                            resources?.translate('contract.list.title') ??
                                'Contracts',
                            resources?.translate('home.card.contracts') ??
                                'Create and review agreements',
                          ),
                        ),
                        MaterialCard(
                          clipBehavior: Clip.antiAlias,
                          borderRadius: BorderRadius.circular(12),
                          padding: const EdgeInsets.all(14),
                          onTap: () => _open(context, ContactsPage.routeName),
                          child: _featureContent(
                            context,
                            Icons.people_outline,
                            resources?.translate('contacts.title') ??
                                'Contacts',
                            resources?.translate('contacts.subtitle') ??
                                'Lenders and borrowers',
                          ),
                        ),
                        MaterialCard(
                          clipBehavior: Clip.antiAlias,
                          borderRadius: BorderRadius.circular(12),
                          padding: const EdgeInsets.all(14),
                          onTap: () =>
                              _open(context, PaymentsHistoryPage.routeName),
                          child: _featureContent(
                            context,
                            Icons.receipt_long_outlined,
                            resources?.translate('payments.history.title') ??
                                'Transaction History',
                            resources?.translate('home.card.history') ??
                                'Review recorded payments',
                          ),
                        ),
                        MaterialCard(
                          clipBehavior: Clip.antiAlias,
                          borderRadius: BorderRadius.circular(12),
                          padding: const EdgeInsets.all(14),
                          onTap: () => _open(context, SettingsPage.routeName),
                          child: _featureContent(
                            context,
                            Icons.settings_outlined,
                            resources?.translate('settings.title') ??
                                'Settings',
                            resources?.translate('home.drawer.settings') ??
                                'Language and appearance',
                          ),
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

  Widget _featureContent(
    BuildContext context,
    IconData icon,
    String title,
    String description,
  ) {
    final theme = Theme.of(context);
    return Column(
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
    return Column(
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
    );
  }
}
