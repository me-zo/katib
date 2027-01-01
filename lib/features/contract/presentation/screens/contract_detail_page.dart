import 'package:katib/app/localization/resources.dart';
import 'package:katib/core/common/widgets/material_card.dart';
import 'package:katib/core/helpers/common_helper.dart';
import 'package:katib/data/database/app_database.dart';
import 'package:katib/features/contacts/presentation/contacts_provider.dart';
import 'package:katib/features/contract/presentation/contract_provider.dart';
import 'package:katib/features/contract/presentation/screens/contract_form_page.dart';
import 'package:katib/features/contract/presentation/screens/contract_parties_page.dart';
import 'package:katib/features/payments/presentation/payments_provider.dart';
import 'package:katib/features/payments/presentation/screens/payment_form_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class ContractDetailPage extends StatefulWidget {
  static const String routeName = '/contract-detail';

  final Contract contract;

  const ContractDetailPage({super.key, required this.contract});

  @override
  State<ContractDetailPage> createState() => _ContractDetailPageState();
}

class _ContractDetailPageState extends State<ContractDetailPage> {
  late Contract contract;

  @override
  void initState() {
    super.initState();
    contract = widget.contract;
    Future.microtask(_refreshData);
  }

  Future<void> _refreshData() async {
    final contractProvider = context.read<ContractProvider>();
    final paymentsProvider = context.read<PaymentsProvider>();
    await contractProvider.loadContractById(contract.id);
    await contractProvider.loadParties(contract.id);
    await contractProvider.loadContracts();
    await paymentsProvider.loadContractPayments(contract.id);
    if (!mounted) return;
    setState(() {
      contract = contractProvider.selectedContract ?? contract;
    });
  }

  Future<void> _recordPayment() async {
    final paid = context.read<PaymentsProvider>().contractPayments.fold<double>(
      0,
      (sum, payment) => sum + payment.amount,
    );
    final remaining = (contract.amount - paid).clamp(0, contract.amount);
    if (remaining <= 0) return;
    final saved = await Navigator.of(context).pushNamed(
      PaymentFormPage.routeName,
      arguments: PaymentFormArguments(
        contract: contract,
        remainingBalance: remaining.toDouble(),
      ),
    );
    if (saved == true && mounted) await _refreshData();
  }

  Future<void> _deletePayment(Payment payment, Resources? resources) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          resources?.translate('payments.delete.title') ?? 'Remove payment?',
        ),
        content: Text(
          resources?.translate('payments.delete.confirm') ?? 'This payment will be removed and the remaining balance recalculated.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(resources?.translate('contract.cancel') ?? 'Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(resources?.translate('contract.delete') ?? 'Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final deleted = await context.read<PaymentsProvider>().deletePayment(
      payment.id,
      contractId: contract.id,
    );
    if (!mounted) return;
    if (deleted) {
      await _refreshData();
      if (mounted) {
        CommonHelper.showSnackBar(context, 'payments.delete.success');
      }
    } else {
      CommonHelper.showSnackBar(context, 'payments.delete.error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final resources = Resources.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          resources?.translate('contract.detail.title') ?? 'Contract Details',
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: resources?.translate('contract.edit') ?? 'Edit',
            onPressed: () async {
              final result = await Navigator.of(context)
                  .pushNamed(ContractFormPage.routeName, arguments: contract);
              if (result == true && context.mounted) {
                Navigator.of(context).pop(true); // Signal refresh to list
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            tooltip: resources?.translate('contract.delete') ?? 'Delete',
            onPressed: () => _confirmDelete(context, resources),
          ),
          IconButton(
            icon: const Icon(Icons.people_alt_outlined),
            tooltip:
                resources?.translate('contract.parties.manage') ??
                'Manage parties',
            onPressed: () async {
              await Navigator.of(context).pushNamed(
                ContractPartiesPage.routeName,
                arguments: contract.id,
              );
              if (mounted) await _refreshData();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Compact contract summary ──
            Consumer<PaymentsProvider>(
              builder: (context, payments, _) {
                final paid = payments.contractPayments.fold<double>(
                  0,
                  (sum, payment) => sum + payment.amount,
                );
                final remaining = (contract.amount - paid)
                    .clamp(0, contract.amount)
                    .toDouble();
                return MaterialCard(
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${contract.amount.toStringAsFixed(2)} ${contract.currency}',
                                style: textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.primary,
                                ),
                              ),
                            ),
                            _buildStatusChip(context, resources),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            minHeight: 6,
                            value: contract.amount <= 0
                                ? 0
                                : (paid / contract.amount).clamp(0.0, 1.0),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            _SummaryMetric(
                              label:
                                  resources?.translate('payments.total') ??
                                  'Total',
                              value:
                                  '${contract.amount.toStringAsFixed(2)} ${contract.currency}',
                            ),
                            _SummaryMetric(
                              label:
                                  resources?.translate('payments.paid') ??
                                  'Paid',
                              value:
                                  '${paid.toStringAsFixed(2)} ${contract.currency}',
                            ),
                            _SummaryMetric(
                              label:
                                  resources?.translate('payments.remaining') ??
                                  'Remaining',
                              value:
                                  '${remaining.toStringAsFixed(2)} ${contract.currency}',
                              valueColor: colorScheme.primary,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 10),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _SectionHeader(
                    icon: Icons.info_outline,
                    title:
                        resources?.translate('contract.detail.info') ??
                        'Contract Information',
                  ),
                  const SizedBox(height: 6),
                  _DetailRow(
                    label: resources?.translate('contract.type') ?? 'Type',
                    value: contract.type == 'deferred'
                        ? (resources?.translate('contract.type.deferred') ??
                              'Deferred')
                        : (resources?.translate('contract.type.immediate') ??
                              'Immediate'),
                  ),
                  if (contract.purpose != null && contract.purpose!.isNotEmpty)
                    _DetailRow(
                      label:
                          resources?.translate('contract.purpose') ?? 'Purpose',
                      value: contract.purpose!,
                    ),
                  _DetailRow(
                    label:
                        resources?.translate('contract.createdDate') ??
                        'Agreement date',
                    value: CommonHelper.formatDate(
                      contract.contractDate ?? contract.createdDate,
                    ),
                  ),
                  if (contract.type == 'deferred' && contract.dueDate != null)
                    _DetailRow(
                      label:
                          resources?.translate('contract.dueDate') ??
                          'Due Date',
                      value: CommonHelper.formatDate(contract.dueDate!),
                    ),
                ],
              ),
            ),
            const Divider(height: 24),

            Consumer<ContractProvider>(
              builder: (context, contractProvider, _) {
                final additionalParties = contractProvider.parties
                    .where(
                      (party) =>
                          party.role != 'lender' && party.role != 'borrower',
                    )
                    .toList();
                final hasGuardian = additionalParties.any(
                  (party) => party.role == 'guardian',
                );
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _SectionHeader(
                        icon: Icons.people_outline,
                        title:
                            resources?.translate('contract.detail.parties') ??
                            'Parties',
                      ),
                      const SizedBox(height: 6),
                      _DetailRow(
                        label:
                            resources?.translate('contract.lender') ?? 'Lender',
                        value: contract.lenderName,
                      ),
                      _DetailRow(
                        label:
                            resources?.translate('contract.borrower') ??
                            'Borrower',
                        value: contract.borrowerName,
                      ),
                      if (!hasGuardian &&
                          contract.guardianName != null &&
                          contract.guardianName!.isNotEmpty)
                        _DetailRow(
                          label:
                              resources?.translate('contract.guardian') ??
                              'Guardian',
                          value: contract.guardianName!,
                        ),
                      ...additionalParties.map(
                        (party) => _DetailRow(
                          label:
                              resources?.translate(
                                'contract.party.role.${party.role}',
                              ) ??
                              party.role,
                          value: party.representedRole == null
                              ? party.name
                              : '${party.name} · ${resources?.translate('contract.party.represents') ?? 'Represents'}: ${resources?.translate('contract.party.role.${party.representedRole}') ?? party.representedRole}',
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

            if (contract.notes != null && contract.notes!.isNotEmpty) ...[
              const Divider(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _SectionHeader(
                      icon: Icons.notes,
                      title: resources?.translate('contract.notes') ?? 'Notes',
                    ),
                    const SizedBox(height: 8),
                    Text(contract.notes!, style: textTheme.bodyMedium),
                  ],
                ),
              ),
            ],
            const Divider(height: 24),

            // ── Payment ledger stays at the end of contract details ──
            Consumer<PaymentsProvider>(
              builder: (context, payments, _) {
                final paid = payments.contractPayments.fold<double>(
                  0,
                  (sum, payment) => sum + payment.amount,
                );
                final remaining = (contract.amount - paid)
                    .clamp(0, contract.amount)
                    .toDouble();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _SectionHeader(
                      icon: Icons.receipt_long_outlined,
                      title:
                          resources?.translate('payments.section.title') ??
                          'Payments',
                    ),
                    const SizedBox(height: 6),
                    if (remaining > 0)
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: FilledButton.tonalIcon(
                          onPressed: payments.isBusy ? null : _recordPayment,
                          icon: const Icon(Icons.add),
                          label: Text(
                            resources?.translate('payments.record') ??
                                'Record payment',
                          ),
                        ),
                      ),
                    if (payments.isBusy && payments.contractPayments.isEmpty)
                      const Center(child: CircularProgressIndicator())
                    else if (payments.contractPayments.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          resources?.translate('payments.empty') ??
                              'No payments have been recorded.',
                        ),
                      )
                    else
                      ...payments.contractPayments.map(
                        (payment) => Column(
                          children: [
                            ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              dense: true,
                              leading: const Icon(Icons.payments_outlined),
                              title: Text(
                                '${payment.amount.toStringAsFixed(2)} ${contract.currency}',
                              ),
                              subtitle: Text(
                                '${CommonHelper.formatDate(payment.paymentDate)}${payment.notes == null ? '' : '\n${payment.notes}'}',
                              ),
                              isThreeLine: payment.notes != null,
                              trailing: IconButton(
                                tooltip:
                                    resources?.translate(
                                      'payments.delete.title',
                                    ) ??
                                    'Remove payment',
                                icon: const Icon(Icons.delete_outline),
                                onPressed: payments.isBusy
                                    ? null
                                    : () => _deletePayment(payment, resources),
                              ),
                            ),
                            const Divider(height: 1),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(BuildContext context, Resources? resources) {
    Color color;
    switch (contract.status) {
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

    final label =
        resources?.translate('contract.status.${contract.status}') ??
        contract.status;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    Resources? resources,
  ) async {
    var deleteContactsChoice = false;
    final deleteContacts = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(
            resources?.translate('contract.delete.title') ?? 'Delete Contract',
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                resources?.translate('contract.delete.confirm') ?? 'Are you sure you want to delete this contract? This action cannot be undone.',
              ),
              const SizedBox(height: 8),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: deleteContactsChoice,
                onChanged: (value) =>
                    setDialogState(() => deleteContactsChoice = value ?? false),
                title: Text(
                  resources?.translate('contract.delete.contacts') ??
                      'Also delete involved contacts',
                ),
                subtitle: Text(
                  resources?.translate('contract.delete.contactsWarning') ?? 'This removes them from your contacts list, including where they are used by other contracts.',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(resources?.translate('contract.cancel') ?? 'Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(deleteContactsChoice),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: Text(resources?.translate('contract.delete') ?? 'Delete'),
            ),
          ],
        ),
      ),
    );
    if (deleteContacts == null || !context.mounted) return;
    final provider = context.read<ContractProvider>();
    final success = await provider.deleteContract(
      contract.id,
      deleteContacts: deleteContacts,
    );
    if (success && deleteContacts && context.mounted) {
      await context.read<ContactsProvider>().loadContacts();
    }
    if (success && context.mounted) {
      CommonHelper.showSnackBar(context, 'contract.delete.success');
      Navigator.of(context).pop(true);
    } else if (context.mounted) {
      CommonHelper.showSnackBar(context, 'contract.delete.error');
    }
  }
}

class _SummaryMetric extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _SummaryMetric({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelLarge?.copyWith(
              color: valueColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Section Header ────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SectionHeader({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

// ─── Detail Row ────────────────────────────────────────────────────────

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: Colors.grey[600]),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
