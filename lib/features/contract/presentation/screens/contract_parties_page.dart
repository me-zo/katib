import 'package:katib/app/localization/resources.dart';
import 'package:katib/core/common/widgets/material_card.dart';
import 'package:katib/core/helpers/common_helper.dart';
import 'package:katib/data/database/app_database.dart';
import 'package:katib/features/contacts/presentation/contacts_provider.dart';
import 'package:katib/features/contacts/presentation/widgets/contact_autocomplete_field.dart';
import 'package:katib/features/contract/presentation/contract_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class ContractPartiesPage extends StatefulWidget {
  static const String routeName = '/contract-parties';

  final int contractId;

  const ContractPartiesPage({super.key, required this.contractId});

  @override
  State<ContractPartiesPage> createState() => _ContractPartiesPageState();
}

class _ContractPartiesPageState extends State<ContractPartiesPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ContractProvider>().loadParties(widget.contractId);
      context.read<ContactsProvider>().loadContacts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final resources = Resources.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          resources?.translate('contract.parties.title') ?? 'Contract Parties',
        ),
      ),
      body: Consumer<ContractProvider>(
        builder: (context, provider, _) {
          if (provider.isBusy && provider.parties.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.errorMessage != null && provider.parties.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.error_outline, color: colorScheme.error, size: 48),
                  const SizedBox(height: 12),
                  Text(
                    resources?.translate(provider.errorMessage!) ??
                        provider.errorMessage!,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => provider.loadParties(widget.contractId),
                    child: Text(
                      resources?.translate('contract.retry') ?? 'Retry',
                    ),
                  ),
                ],
              ),
            );
          }
          if (provider.parties.isEmpty) {
            return Center(
              child: Text(
                resources?.translate('contract.parties.empty') ??
                    'No parties have been added.',
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: provider.parties.length,
            itemBuilder: (context, index) {
              final party = provider.parties[index];
              final isEditable =
                  party.role == 'witness' || party.role == 'guardian';
              return MaterialCard(
                borderRadius: BorderRadius.circular(12),
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(child: Icon(_roleIcon(party.role))),
                  title: Text(party.name),
                  subtitle: Text(_subtitle(party, resources)),
                  isThreeLine:
                      party.contact != null ||
                      party.relationship != null ||
                      party.representedRole != null,
                  trailing: isEditable
                      ? PopupMenuButton<String>(
                          onSelected: (action) {
                            if (action == 'edit') {
                              _editParty(context, provider, party);
                            } else {
                              _deleteParty(context, provider, party);
                            }
                          },
                          itemBuilder: (_) => [
                            PopupMenuItem(
                              value: 'edit',
                              child: Text(
                                resources?.translate('contract.edit') ?? 'Edit',
                              ),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Text(
                                resources?.translate('contract.delete') ??
                                    'Delete',
                              ),
                            ),
                          ],
                        )
                      : null,
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _editParty(context, context.read<ContractProvider>()),
        child: const Icon(Icons.person_add_alt_1),
      ),
    );
  }

  String _subtitle(ContractParty party, Resources? resources) {
    final details = <String>[
      resources?.translate('contract.party.role.${party.role}') ?? party.role,
      if (party.contact != null && party.contact!.isNotEmpty) party.contact!,
      if (party.relationship != null && party.relationship!.isNotEmpty)
        party.relationship!,
      if (party.representedRole != null)
        '${resources?.translate('contract.party.represents') ?? 'Represents'}: '
            '${resources?.translate('contract.party.role.${party.representedRole}') ?? party.representedRole}',
    ];
    return details.join(' · ');
  }

  IconData _roleIcon(String role) => switch (role) {
    'witness' => Icons.visibility_outlined,
    'guardian' => Icons.shield_outlined,
    'lender' => Icons.person_outline,
    _ => Icons.person,
  };

  Future<void> _editParty(
    BuildContext context,
    ContractProvider provider, [
    ContractParty? party,
  ]) async {
    final existingRoles = provider.parties.map((item) => item.role).toSet();
    final availableRoles = ['witness', 'guardian', 'lender', 'borrower']
        .where(
          (role) =>
              party?.role == role ||
              role == 'witness' ||
              role == 'guardian' ||
              !existingRoles.contains(role),
        )
        .toList();
    final draft = await showDialog<_PartyDraft>(
      context: context,
      builder: (_) => _PartyDialog(
        party: party,
        availableRoles: availableRoles,
        contacts: context.read<ContactsProvider>().contacts,
      ),
    );
    if (draft == null || !context.mounted) return;

    final success = await provider.saveParty(
      id: party?.id,
      contractId: widget.contractId,
      role: draft.role,
      name: draft.name,
      contactId: draft.contactId,
      contact: draft.contact,
      relationship: draft.relationship,
      representedRole: draft.representedRole,
    );
    if (!context.mounted) return;
    if (success) {
      await context.read<ContactsProvider>().loadContacts();
      if (!context.mounted) return;
      CommonHelper.showSnackBar(
        context,
        party == null
            ? 'contract.party.add.success'
            : 'contract.party.update.success',
      );
    } else {
      final error = provider.errorMessage ?? 'core.fixtures.unknownError';
      CommonHelper.showSnackBarDirect(
        context,
        Resources.of(context)?.translate(error) ?? error,
      );
    }
  }

  Future<void> _deleteParty(
    BuildContext context,
    ContractProvider provider,
    ContractParty party,
  ) async {
    final resources = Resources.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          resources?.translate('contract.party.delete.title') ??
              'Remove party?',
        ),
        content: Text(
          resources?.translate('contract.party.delete.confirm') ??
              'This party will be removed from the contract.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(resources?.translate('contract.cancel') ?? 'Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(resources?.translate('contract.delete') ?? 'Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final success = await provider.deleteParty(party.id, widget.contractId);
    if (!context.mounted) return;
    if (success) {
      CommonHelper.showSnackBar(context, 'contract.party.delete.success');
    } else {
      final error = provider.errorMessage ?? 'core.fixtures.unknownError';
      CommonHelper.showSnackBarDirect(
        context,
        Resources.of(context)?.translate(error) ?? error,
      );
    }
  }
}

class _PartyDraft {
  final String role;
  final String name;
  final int? contactId;
  final String? contact;
  final String? relationship;
  final String? representedRole;

  const _PartyDraft({
    required this.role,
    required this.name,
    this.contactId,
    this.contact,
    this.relationship,
    this.representedRole,
  });
}

class _PartyDialog extends StatefulWidget {
  final ContractParty? party;
  final List<String> availableRoles;
  final List<Contact> contacts;

  const _PartyDialog({
    required this.party,
    required this.availableRoles,
    required this.contacts,
  });

  @override
  State<_PartyDialog> createState() => _PartyDialogState();
}

class _PartyDialogState extends State<_PartyDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _contactController;
  late final TextEditingController _relationshipController;
  late String _role;
  late String? _representedRole;
  int? _contactId;

  @override
  void initState() {
    super.initState();
    final party = widget.party;
    _nameController = TextEditingController(text: party?.name ?? '');
    _contactController = TextEditingController(text: party?.contact ?? '');
    _relationshipController = TextEditingController(
      text: party?.relationship ?? '',
    );
    _role = party?.role ?? widget.availableRoles.first;
    _representedRole = party?.representedRole ?? 'borrower';
    _contactId = party?.contactId;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _contactController.dispose();
    _relationshipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final resources = Resources.of(context);
    String label(String key, String fallback) =>
        resources?.translate(key) ?? fallback;

    return AlertDialog(
      title: Text(
        label(
          widget.party == null
              ? 'contract.party.add.title'
              : 'contract.party.edit.title',
          widget.party == null ? 'Add party' : 'Edit party',
        ),
      ),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: _role,
                decoration: InputDecoration(
                  labelText: label('contract.party.role', 'Role'),
                  border: const OutlineInputBorder(),
                ),
                items: widget.availableRoles
                    .map(
                      (role) => DropdownMenuItem(
                        value: role,
                        child: Text(label('contract.party.role.$role', role)),
                      ),
                    )
                    .toList(),
                onChanged: widget.party == null
                    ? (role) {
                        if (role != null) setState(() => _role = role);
                      }
                    : null,
              ),
              const SizedBox(height: 12),
              ContactAutocompleteField(
                controller: _nameController,
                contacts: widget.contacts,
                decoration: InputDecoration(
                  labelText: label('contract.party.name', 'Name'),
                  border: const OutlineInputBorder(),
                ),
                onContactChanged: (contact) {
                  _contactId = contact?.id;
                  if (contact != null &&
                      _contactController.text.trim().isEmpty) {
                    _contactController.text = contact.contact ?? '';
                  }
                },
                validator: (value) => value == null || value.trim().isEmpty
                    ? label('contract.validation.required', 'Required')
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _contactController,
                decoration: InputDecoration(
                  labelText: label('contract.party.contact', 'Contact details'),
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _relationshipController,
                decoration: InputDecoration(
                  labelText: label(
                    'contract.party.relationship',
                    'Relationship / notes',
                  ),
                  border: const OutlineInputBorder(),
                ),
              ),
              if (_role == 'guardian') ...[
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _representedRole,
                  decoration: InputDecoration(
                    labelText: label('contract.party.represents', 'Represents'),
                    border: const OutlineInputBorder(),
                  ),
                  items: ['lender', 'borrower']
                      .map(
                        (role) => DropdownMenuItem(
                          value: role,
                          child: Text(label('contract.party.role.$role', role)),
                        ),
                      )
                      .toList(),
                  onChanged: (role) => setState(() => _representedRole = role),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(label('contract.cancel', 'Cancel')),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(
              context,
              _PartyDraft(
                role: _role,
                name: _nameController.text.trim(),
                contactId: _contactId,
                contact: _contactController.text.trim(),
                relationship: _relationshipController.text.trim(),
                representedRole: _role == 'guardian' ? _representedRole : null,
              ),
            );
          },
          child: Text(label('contract.form.save', 'Save')),
        ),
      ],
    );
  }
}
