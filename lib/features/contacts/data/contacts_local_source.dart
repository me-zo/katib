import 'package:drift/drift.dart';
import 'package:katib/data/database/app_database.dart';

class ContactsLocalSource {
  final AppDatabase _db;

  ContactsLocalSource(this._db);

  Future<List<Contact>> getContacts() {
    return (_db.select(_db.contacts)
          ..orderBy([(contact) => OrderingTerm(expression: contact.name)]))
        .get();
  }

  Future<int> saveContact(ContactsCompanion entry) {
    return _db.transaction(() async {
      if (!entry.id.present) {
        return _db.into(_db.contacts).insert(entry);
      }

      final id = entry.id.value;
      await _db.update(_db.contacts).replace(
            Contact(
              id: id,
              name: entry.name.value,
              contact: entry.contact.value,
            ),
          );
      final contact = await (_db.select(_db.contacts)
            ..where((row) => row.id.equals(id)))
          .getSingle();
      final linkedParties = await (_db.select(_db.contractParties)
            ..where((party) => party.contactId.equals(id)))
          .get();
      for (final party in linkedParties) {
        await (_db.update(_db.contractParties)
              ..where((row) => row.id.equals(party.id)))
            .write(ContractPartiesCompanion(
          name: Value(contact.name),
          contact: Value(contact.contact),
        ));
        if (party.role == 'lender' ||
            party.role == 'borrower' ||
            party.role == 'guardian') {
          await (_db.update(_db.contracts)
                ..where((contract) => contract.id.equals(party.contractId)))
              .write(switch (party.role) {
            'lender' => ContractsCompanion(lenderName: Value(contact.name)),
            'borrower' => ContractsCompanion(borrowerName: Value(contact.name)),
            _ => ContractsCompanion(guardianName: Value(contact.name)),
          });
        }
      }
      return id;
    });
  }

  Future<int> deleteContact(int id) {
    return _db.transaction(() async {
      await (_db.update(_db.contractParties)
            ..where((party) => party.contactId.equals(id)))
          .write(const ContractPartiesCompanion(contactId: Value(null)));
      return (_db.delete(_db.contacts)
            ..where((contact) => contact.id.equals(id)))
          .go();
    });
  }
}
