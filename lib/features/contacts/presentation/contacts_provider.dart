import 'package:drift/drift.dart';
import 'package:katib/core/common/base_provider.dart';
import 'package:katib/data/database/app_database.dart';
import 'package:katib/features/contacts/domain/contacts_use_cases.dart';

class ContactsProvider extends BaseProvider {
  final GetContacts _getContacts;
  final SaveContact _saveContact;
  final DeleteContact _deleteContact;

  ContactsProvider({
    required GetContacts getContacts,
    required SaveContact saveContact,
    required DeleteContact deleteContact,
  })  : _getContacts = getContacts,
        _saveContact = saveContact,
        _deleteContact = deleteContact;

  List<Contact> _contacts = [];
  List<Contact> get contacts => _contacts;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> loadContacts() async {
    setBusy();
    _errorMessage = null;
    final result = await _getContacts();
    result.fold(
      (failure) => _errorMessage = failure.message,
      (data) => _contacts = data,
    );
    setIdle();
  }

  Future<Contact?> saveContact({
    int? id,
    required String name,
    String? contact,
  }) async {
    setBusy();
    _errorMessage = null;
    final result = await _saveContact(
      ContactsCompanion(
        id: id == null ? const Value.absent() : Value(id),
        name: Value(name),
        contact: Value(contact == null || contact.isEmpty ? null : contact),
      ),
    );

    Contact? savedContact;
    result.fold(
      (failure) => _errorMessage = failure.message,
      (contactId) {
        savedContact = Contact(
          id: contactId,
          name: name,
          contact: contact == null || contact.isEmpty ? null : contact,
        );
      },
    );
    if (savedContact != null) await loadContacts();
    setIdle();
    return savedContact;
  }

  Future<bool> deleteContact(int id) async {
    setBusy();
    _errorMessage = null;
    var success = false;
    final result = await _deleteContact(id);
    result.fold(
      (failure) => _errorMessage = failure.message,
      (_) => success = true,
    );
    if (success) await loadContacts();
    setIdle();
    return success;
  }
}
