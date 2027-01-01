import 'package:katib/core/common/widgets/material_card.dart';
import 'package:katib/core/helpers/common_helper.dart';
import 'package:katib/features/contract/presentation/contract_provider.dart';
import 'package:katib/features/contract/presentation/screens/contract_detail_page.dart';
import 'package:katib/features/contract/presentation/screens/contract_form_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../app/localization/resources.dart';

class ContractListPage extends StatefulWidget {
  static const String routeName = '/contracts';

  const ContractListPage({super.key});

  @override
  State<ContractListPage> createState() => _ContractListPageState();
}

class _ContractListPageState extends State<ContractListPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<ContractProvider>().loadContracts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final resources = Resources.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(resources?.translate('contract.list.title') ?? 'Contracts'),
      ),
      body: Consumer<ContractProvider>(
        builder: (context, provider, _) {
          if (provider.isBusy) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.errorMessage != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 48, color: colorScheme.error),
                  const SizedBox(height: 16),
                  Text(
                    resources?.translate(provider.errorMessage!) ??
                        provider.errorMessage!,
                    style: TextStyle(color: colorScheme.error),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => provider.loadContracts(),
                    child: Text(
                      resources?.translate('contract.retry') ?? 'Retry',
                    ),
                  ),
                ],
              ),
            );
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
                      resources?.translate('home.empty') ?? 'No contracts yet',
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      resources?.translate('contract.list.emptyHint') ??
                          'Tap + to create your first contract',
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: Colors.grey),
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
                final resources = Resources.of(context);
                final colorScheme = Theme.of(context).colorScheme;
                final textTheme = Theme.of(context).textTheme;

                return MaterialCard(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  borderRadius: BorderRadius.circular(12),
                  onTap: () async {
                    final result = await Navigator.of(context).pushNamed(
                      ContractDetailPage.routeName,
                      arguments: contract,
                    );
                    if (result == true && context.mounted) {
                      context.read<ContractProvider>().loadContracts();
                    }
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _TypeBadge(type: contract.type, resources: resources),
                          const Spacer(),
                          _StatusChip(
                            status: contract.status,
                            resources: resources,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${contract.amount.toStringAsFixed(2)} ${contract.currency}',
                        style: textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.primary,
                        ),
                      ),
                      if (contract.purpose != null &&
                          contract.purpose!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          contract.purpose!,
                          style: textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Icon(
                            Icons.person_outline,
                            size: 16,
                            color: Colors.grey[600],
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '${resources?.translate('contract.lender') ?? 'Lender'}: ${contract.lenderName}',
                              style: textTheme.bodySmall,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Icon(Icons.person, size: 16, color: Colors.grey[600]),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '${resources?.translate('contract.borrower') ?? 'Borrower'}: ${contract.borrowerName}',
                              style: textTheme.bodySmall,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      if (contract.dueDate != null) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today,
                              size: 14,
                              color: Colors.grey[600],
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${resources?.translate('contract.dueDate') ?? 'Due'}: ${CommonHelper.formatDate(contract.dueDate!)}',
                              style: textTheme.bodySmall?.copyWith(
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final created = await Navigator.of(context)
              .pushNamed(ContractFormPage.routeName);
          if (created == true && mounted) {
            context.read<ContractProvider>().loadContracts();
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

// ─── Type Badge ────────────────────────────────────────────────────────

class _TypeBadge extends StatelessWidget {
  final String type;
  final Resources? resources;

  const _TypeBadge({required this.type, required this.resources});

  @override
  Widget build(BuildContext context) {
    final isDeferred = type == 'deferred';
    final color = isDeferred ? Colors.orange : Colors.blue;
    final label = isDeferred
        ? (resources?.translate('contract.type.deferred') ?? 'Deferred')
        : (resources?.translate('contract.type.immediate') ?? 'Immediate');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

// ─── Status Chip ───────────────────────────────────────────────────────

class _StatusChip extends StatelessWidget {
  final String status;
  final Resources? resources;

  const _StatusChip({required this.status, required this.resources});

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (status) {
      case 'active':
        color = Colors.green;
        break;
      case 'settled':
        color = Colors.blue;
        break;
      case 'overdue':
        color = Colors.red;
        break;
      case 'draft':
      default:
        color = Colors.grey;
    }

    final label = resources?.translate('contract.status.$status') ?? status;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
