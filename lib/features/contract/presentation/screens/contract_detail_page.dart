import 'package:katib/app/localization/resources.dart';
import 'package:katib/core/helpers/common_helper.dart';
import 'package:katib/data/database/app_database.dart';
import 'package:katib/features/contacts/presentation/contacts_provider.dart';
import 'package:katib/features/contract/presentation/contract_provider.dart';
import 'package:katib/features/contract/presentation/screens/contract_form_page.dart';
import 'package:katib/features/contract/presentation/screens/contract_parties_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class ContractDetailPage extends StatelessWidget {
  static const String routeName = '/contract-detail';

  final Contract contract;

  const ContractDetailPage({super.key, required this.contract});

  @override
  Widget build(BuildContext context) {
    final resources = Resources.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(resources?.translate('contract.detail.title') ??
            'Contract Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: resources?.translate('contract.edit') ?? 'Edit',
            onPressed: () async {
              final result = await Navigator.of(context).pushNamed(
                ContractFormPage.routeName,
                arguments: contract,
              );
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
            tooltip: resources?.translate('contract.parties.manage') ??
                'Manage parties',
            onPressed: () => Navigator.of(context).pushNamed(
              ContractPartiesPage.routeName,
              arguments: contract.id,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Amount Card ──
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Icon(Icons.account_balance_wallet,
                        size: 40, color: colorScheme.primary),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            resources?.translate('contract.amount') ?? 'Amount',
                            style: textTheme.bodySmall
                                ?.copyWith(color: Colors.grey),
                          ),
                          Text(
                            '${contract.amount.toStringAsFixed(2)} ${contract.currency}',
                            style: textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _buildStatusChip(context, resources),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // ── Contract Info ──
            _SectionHeader(
              icon: Icons.info_outline,
              title: resources?.translate('contract.detail.info') ??
                  'Contract Information',
            ),
            const SizedBox(height: 8),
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
                label: resources?.translate('contract.purpose') ?? 'Purpose',
                value: contract.purpose!,
              ),
            _DetailRow(
              label: resources?.translate('contract.createdDate') ?? 'Created',
              value: CommonHelper.formatDate(contract.createdDate),
            ),
            if (contract.dueDate != null)
              _DetailRow(
                label: resources?.translate('contract.dueDate') ?? 'Due Date',
                value: CommonHelper.formatDate(contract.dueDate!),
              ),
            const Divider(height: 32),

            // ── Parties ──
            _SectionHeader(
              icon: Icons.people_outline,
              title:
                  resources?.translate('contract.detail.parties') ?? 'Parties',
            ),
            const SizedBox(height: 8),
            _DetailRow(
              label: resources?.translate('contract.lender') ?? 'Lender',
              value: contract.lenderName,
            ),
            _DetailRow(
              label: resources?.translate('contract.borrower') ?? 'Borrower',
              value: contract.borrowerName,
            ),
            if (contract.guardianName != null &&
                contract.guardianName!.isNotEmpty)
              _DetailRow(
                label: resources?.translate('contract.guardian') ?? 'Guardian',
                value: contract.guardianName!,
              ),
            const Divider(height: 32),

            // ── Notes ──
            if (contract.notes != null && contract.notes!.isNotEmpty) ...[
              _SectionHeader(
                icon: Icons.notes,
                title: resources?.translate('contract.notes') ?? 'Notes',
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    contract.notes!,
                    style: textTheme.bodyMedium,
                  ),
                ),
              ),
            ],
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

    final label = resources?.translate('contract.status.${contract.status}') ??
        contract.status;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style:
            TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 13),
      ),
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, Resources? resources) async {
    var deleteContactsChoice = false;
    final deleteContacts = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(resources?.translate('contract.delete.title') ??
              'Delete Contract'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(resources?.translate('contract.delete.confirm') ??
                  'Are you sure you want to delete this contract? This action cannot be undone.'),
              const SizedBox(height: 8),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: deleteContactsChoice,
                onChanged: (value) => setDialogState(
                  () => deleteContactsChoice = value ?? false,
                ),
                title: Text(resources?.translate('contract.delete.contacts') ??
                    'Also delete involved contacts'),
                subtitle: Text(resources
                        ?.translate('contract.delete.contactsWarning') ??
                    'This removes them from your contacts list, including where they are used by other contracts.'),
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
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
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
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: Colors.grey[600]),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
