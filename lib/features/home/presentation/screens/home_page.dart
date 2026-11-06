import 'package:flutter/material.dart';
import 'package:katib/core/exports.dart';
import 'package:katib/features/contract/presentation/manager/contract_provider.dart';
import 'package:katib/features/contract/presentation/screens/contract_detail_page.dart';
import 'package:katib/features/contract/presentation/screens/contract_form_page.dart';
import 'package:katib/features/settings/presentation/screens/settings_page.dart';
import 'package:provider/provider.dart';

class HomePage extends StatelessWidget {
  static const String routeName = '/home';

  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final resources = Resources.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(resources?.translate('home.title') ?? 'Contracts'),
        actions: [
          IconButton(
            tooltip: resources?.translate('settings.title') ?? 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () =>
                Navigator.of(context).pushNamed(SettingsPage.routeName),
          ),
        ],
      ),
      body: Consumer<ContractProvider>(
        builder: (context, provider, _) {
          if (provider.isBusy && provider.contracts.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.contracts.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.description_outlined,
                      size: 80,
                      color: colorScheme.primary.withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      resources?.translate('home.subtitle') ??
                          'Record your contracts with justice',
                      style: Theme.of(context).textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      resources?.translate('home.empty') ?? 'No contracts yet',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey,
                          ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => provider.loadContracts(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.contracts.length,
              itemBuilder: (context, index) {
                final contract = provider.contracts[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    leading: CircleAvatar(
                      backgroundColor: contract.type == 'deferred'
                          ? Colors.orange.withValues(alpha: 0.15)
                          : Colors.blue.withValues(alpha: 0.15),
                      child: Icon(
                        contract.type == 'deferred'
                            ? Icons.schedule
                            : Icons.flash_on,
                        color: contract.type == 'deferred'
                            ? Colors.orange
                            : Colors.blue,
                      ),
                    ),
                    title: Text(
                      '${contract.amount.toStringAsFixed(2)} ${contract.currency}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      '${contract.lenderName} → ${contract.borrowerName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Text(
                      contract.status,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _statusColor(contract.status),
                      ),
                    ),
                    onTap: () async {
                      final result = await Navigator.of(context).pushNamed(
                        ContractDetailPage.routeName,
                        arguments: contract,
                      );
                      if (result == true && context.mounted) {
                        provider.loadContracts();
                      }
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final created = await Navigator.of(context).pushNamed(
            ContractFormPage.routeName,
          );
          if (created == true && context.mounted) {
            context.read<ContractProvider>().loadContracts();
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  static Color _statusColor(String status) {
    switch (status) {
      case 'active':
        return Colors.green;
      case 'settled':
        return Colors.blue;
      case 'overdue':
        return Colors.red;
      case 'draft':
      default:
        return Colors.grey;
    }
  }
}
