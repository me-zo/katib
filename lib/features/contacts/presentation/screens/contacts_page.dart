import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_contacts/flutter_contacts.dart' as phone_contacts;
import 'package:katib/core/common/widgets/material_card.dart';
import 'package:katib/core/helpers/common_helper.dart';
import 'package:katib/data/database/app_database.dart';
import 'package:katib/features/contacts/presentation/contacts_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../app/localization/resources.dart';

class ContactsPage extends StatefulWidget {
  static const String routeName = '/contacts';

  final bool selectionMode;

  const ContactsPage({super.key, this.selectionMode = false});

  @override
  State<ContactsPage> createState() => _ContactsPageState();
}

class _ContactsPageState extends State<ContactsPage> {
  @override
  void initState() {
    super.initState();
    //todo make this async and await the loadContacts() method to avoid race conditions
    WidgetsBinding.instance.addPostFrameCallback((_) {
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
          resources?.translate(
                widget.selectionMode
                    ? 'contacts.select.title'
                    : 'contacts.title',
              ) ??
              (widget.selectionMode ? 'Choose a contact' : 'Contacts'),
        ),
        actions: [
          if (_supportsSystemContactPicker)
            IconButton(
              tooltip:
                  resources?.translate('contacts.import') ??
                  'Import from phone',
              onPressed: _importFromPhone,
              icon: const Icon(Icons.contact_phone_outlined),
            ),
        ],
      ),
      body: Consumer<ContactsProvider>(
        builder: (context, provider, _) {
          if (provider.isBusy && provider.contacts.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.errorMessage != null && provider.contacts.isEmpty) {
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
                  TextButton(
                    onPressed: provider.loadContacts,
                    child: Text(
                      resources?.translate('contract.retry') ?? 'Retry',
                    ),
                  ),
                ],
              ),
            );
          }
          if (provider.contacts.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  resources?.translate('contacts.empty') ??
                      'Add a contact or import one from your phone.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: provider.loadContacts,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.contacts.length,
              itemBuilder: (context, index) {
                final contact = provider.contacts[index];
                return MaterialCard(
                  borderRadius: BorderRadius.circular(12),
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.person_outline),
                    ),
                    title: Text(contact.name),
                    subtitle: contact.contact?.isNotEmpty == true
                        ? Text(contact.contact!)
                        : null,
                    onTap: widget.selectionMode
                        ? () => Navigator.of(context).pop(contact)
                        : null,
                    trailing: widget.selectionMode
                        ? null
                        : PopupMenuButton<String>(
                            onSelected: (action) {
                              if (action == 'edit') {
                                _editContact(context, provider, contact);
                              } else {
                                _deleteContact(context, provider, contact);
                              }
                            },
                            itemBuilder: (_) => [
                              PopupMenuItem(
                                value: 'edit',
                                child: Text(
                                  resources?.translate('contract.edit') ??
                                      'Edit',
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
                          ),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: resources?.translate('contacts.add') ?? 'Add contact',
        onPressed: () =>
            _editContact(context, context.read<ContactsProvider>()),
        child: const Icon(Icons.person_add_alt_1),
      ),
    );
  }

  bool get _supportsSystemContactPicker =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> _importFromPhone() async {
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        final permission = await phone_contacts.FlutterContacts.permissions
            .request(phone_contacts.PermissionType.read);
        if (permission != phone_contacts.PermissionStatus.granted &&
            permission != phone_contacts.PermissionStatus.limited) {
          if (mounted) {
            CommonHelper.showSnackBar(
              context,
              'contacts.import.permissionRequired',
            );
          }
          return;
        }
      }
      final picked = await phone_contacts.FlutterContacts.native.showPicker(
        properties: {
          phone_contacts.ContactProperty.phone,
          phone_contacts.ContactProperty.email,
        },
      );
      if (picked == null || !mounted) return;

      final name = picked.displayName?.trim() ?? '';
      if (name.isEmpty) {
        CommonHelper.showSnackBar(context, 'contacts.import.noName');
        return;
      }
      final details = <String>[
        if (picked.phones.isNotEmpty) picked.phones.first.number,
        if (picked.emails.isNotEmpty) picked.emails.first.address,
      ].where((value) => value.trim().isNotEmpty).toList();
      final provider = context.read<ContactsProvider>();
      final existing = provider.contacts.where(
        (contact) =>
            contact.name.toLowerCase() == name.toLowerCase() &&
            (contact.contact ?? '') == details.join(' · '),
      );
      final saved = existing.isNotEmpty
          ? existing.first
          : await provider.saveContact(
              name: name,
              contact: details.isEmpty ? null : details.join(' · '),
            );

      if (!mounted || saved == null) return;
      if (widget.selectionMode) {
        Navigator.of(context).pop(saved);
      } else {
        CommonHelper.showSnackBar(context, 'contacts.import.success');
      }
    } on PlatformException catch (error) {
      if (mounted) {
        CommonHelper.showSnackBarDirect(context, error.message ?? error.code);
      }
    }
  }

  Future<void> _editContact(
    BuildContext context,
    ContactsProvider provider, [
    Contact? contact,
  ]) async {
    final draft = await showDialog<_ContactDraft>(
      context: context,
      builder: (_) => _ContactDialog(contact: contact),
    );
    if (draft == null || !context.mounted) return;

    final saved = await provider.saveContact(
      id: contact?.id,
      name: draft.name,
      contact: draft.contact,
    );
    if (!context.mounted) return;
    if (saved == null) {
      final error = provider.errorMessage ?? 'core.fixtures.unknownError';
      CommonHelper.showSnackBarDirect(
        context,
        Resources.of(context)?.translate(error) ?? error,
      );
      return;
    }
    if (widget.selectionMode) {
      Navigator.of(context).pop(saved);
    } else {
      CommonHelper.showSnackBar(
        context,
        contact == null ? 'contacts.add.success' : 'contacts.update.success',
      );
    }
  }

  Future<void> _deleteContact(
    BuildContext context,
    ContactsProvider provider,
    Contact contact,
  ) async {
    final resources = Resources.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          resources?.translate('contacts.delete.title') ?? 'Delete contact?',
        ),
        content: Text(
          resources?.translate('contacts.delete.confirm') ??
              'Contract records will keep a copy of this contact’s details.',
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
    final success = await provider.deleteContact(contact.id);
    if (!context.mounted) return;
    if (success) {
      CommonHelper.showSnackBar(context, 'contacts.delete.success');
    } else {
      final error = provider.errorMessage ?? 'core.fixtures.unknownError';
      CommonHelper.showSnackBarDirect(
        context,
        Resources.of(context)?.translate(error) ?? error,
      );
    }
  }
}

class _ContactDraft {
  final String name;
  final String? contact;

  const _ContactDraft({required this.name, this.contact});
}

class _ContactDialog extends StatefulWidget {
  final Contact? contact;

  const _ContactDialog({required this.contact});

  @override
  State<_ContactDialog> createState() => _ContactDialogState();
}

class _ContactDialogState extends State<_ContactDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _detailsController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.contact?.name ?? '');
    _detailsController = TextEditingController(
      text: widget.contact?.contact ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _detailsController.dispose();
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
          widget.contact == null ? 'contacts.add' : 'contacts.edit',
          widget.contact == null ? 'Add contact' : 'Edit contact',
        ),
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              autofocus: true,
              decoration: InputDecoration(
                labelText: label('contacts.name', 'Name'),
                border: const OutlineInputBorder(),
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? label('contract.validation.required', 'Required')
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _detailsController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: label(
                  'contacts.details',
                  'Phone or email (optional)',
                ),
                border: const OutlineInputBorder(),
              ),
            ),
          ],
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
            final details = _detailsController.text.trim();
            Navigator.pop(
              context,
              _ContactDraft(
                name: _nameController.text.trim(),
                contact: details.isEmpty ? null : details,
              ),
            );
          },
          child: Text(label('contract.form.save', 'Save')),
        ),
      ],
    );
  }
}
