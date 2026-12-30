import 'package:drift/drift.dart';
import 'package:katib/data/database/app_database.dart';

class ContractLocalSource {
  final AppDatabase _db;

  ContractLocalSource(this._db);

  Future<List<Contract>> getAllContracts() {
    return (_db.select(_db.contracts)
          ..orderBy([
            (t) => OrderingTerm(
                expression: t.createdDate, mode: OrderingMode.desc),
          ]))
        .get();
  }

  Stream<List<Contract>> watchAllContracts() {
    return (_db.select(_db.contracts)
          ..orderBy([
            (t) => OrderingTerm(
                expression: t.createdDate, mode: OrderingMode.desc),
          ]))
        .watch();
  }

  Future<Contract> getContractById(int id) {
    return (_db.select(_db.contracts)..where((t) => t.id.equals(id)))
        .getSingle();
  }

  Future<int> insertContract(
    ContractsCompanion entry, {
    int? lenderContactId,
    int? borrowerContactId,
  }) {
    return _db.transaction(() async {
      final id = await _db.into(_db.contracts).insert(entry);
      await _syncPartyRole(
        id,
        'lender',
        entry.lenderName.value,
        contactId: lenderContactId,
      );
      await _syncPartyRole(
        id,
        'borrower',
        entry.borrowerName.value,
        contactId: borrowerContactId,
      );
      final guardian = entry.guardianName.value;
      if (guardian != null && guardian.trim().isNotEmpty) {
        await _syncPartyRole(
          id,
          'guardian',
          guardian,
          representedRole: 'borrower',
        );
      }
      return id;
    });
  }

  Future<bool> updateContract(
    Contract contract, {
    int? lenderContactId,
    int? borrowerContactId,
  }) {
    return _db.transaction(() async {
      final updated = await _db.update(_db.contracts).replace(contract);
      if (updated) {
        await _syncPartyRole(
          contract.id,
          'lender',
          contract.lenderName,
          contactId: lenderContactId,
        );
        await _syncPartyRole(
          contract.id,
          'borrower',
          contract.borrowerName,
          contactId: borrowerContactId,
        );
        final guardian = contract.guardianName;
        if (guardian == null || guardian.trim().isEmpty) {
          await (_db.delete(_db.contractParties)
                ..where((party) =>
                    party.contractId.equals(contract.id) &
                    party.role.equals('guardian')))
              .go();
        } else {
          await _syncPartyRole(contract.id, 'guardian', guardian);
        }
      }
      return updated;
    });
  }

  Future<List<ContractParty>> getParties(int contractId) {
    return (_db.select(_db.contractParties)
          ..where((party) => party.contractId.equals(contractId))
          ..orderBy([(party) => OrderingTerm(expression: party.id)]))
        .get();
  }

  Future<int> saveParty(ContractPartiesCompanion party) {
    return _db.transaction(() async {
      final name = party.name.value.trim();
      final contactDetails = party.contact.present ? party.contact.value : null;
      final contactId = await _resolveContact(
        name,
        contactId: party.contactId.present ? party.contactId.value : null,
        details: contactDetails,
      );
      final savedParty = ContractPartiesCompanion(
        id: party.id,
        contractId: party.contractId,
        contactId: Value(contactId),
        role: party.role,
        name: Value(name),
        contact: party.contact,
        relationship: party.relationship,
        representedRole: party.representedRole,
      );
      final id = party.id.present
          ? await _db.update(_db.contractParties).write(savedParty)
          : await _db.into(_db.contractParties).insert(savedParty);
      final contractId = party.contractId.value;
      switch (party.role.value) {
        case 'lender':
          await (_db.update(_db.contracts)
                ..where((contract) => contract.id.equals(contractId)))
              .write(ContractsCompanion(lenderName: Value(name)));
        case 'borrower':
          await (_db.update(_db.contracts)
                ..where((contract) => contract.id.equals(contractId)))
              .write(ContractsCompanion(borrowerName: Value(name)));
        case 'guardian':
          await (_db.update(_db.contracts)
                ..where((contract) => contract.id.equals(contractId)))
              .write(ContractsCompanion(guardianName: Value(name)));
      }
      return id;
    });
  }

  Future<int> deleteParty(int id) {
    return _db.transaction(() async {
      final party = await (_db.select(_db.contractParties)
            ..where((row) => row.id.equals(id)))
          .getSingle();
      if (party.role == 'guardian') {
        await (_db.update(_db.contracts)
              ..where((contract) => contract.id.equals(party.contractId)))
            .write(const ContractsCompanion(guardianName: Value(null)));
      }
      return (_db.delete(_db.contractParties)
            ..where((row) => row.id.equals(id)))
          .go();
    });
  }

  Future<int> deleteContract(int id, {bool deleteContacts = false}) {
    return _db.transaction(() async {
      final parties = await getParties(id);
      final contactIds =
          parties.map((party) => party.contactId).whereType<int>().toSet();
      final deleted = await (_db.delete(_db.contracts)
            ..where((contract) => contract.id.equals(id)))
          .go();
      if (deleteContacts && contactIds.isNotEmpty) {
        await (_db.delete(_db.contacts)
              ..where((contact) => contact.id.isIn(contactIds)))
            .go();
      }
      return deleted;
    });
  }

  Future<void> _syncPartyRole(
    int contractId,
    String role,
    String name, {
    int? contactId,
    String? representedRole,
  }) async {
    final resolvedContactId = await _resolveContact(name, contactId: contactId);
    final linkedContact = await (_db.select(_db.contacts)
          ..where((contact) => contact.id.equals(resolvedContactId)))
        .getSingle();
    final existing = await (_db.select(_db.contractParties)
          ..where((party) =>
              party.contractId.equals(contractId) & party.role.equals(role)))
        .getSingleOrNull();

    if (existing == null) {
      await _db.into(_db.contractParties).insert(
            ContractPartiesCompanion.insert(
              contractId: contractId,
              role: role,
              name: name,
              contactId: Value(resolvedContactId),
              contact: Value(linkedContact.contact),
              representedRole: Value(representedRole),
            ),
          );
      return;
    }

    await (_db.update(_db.contractParties)
          ..where((party) => party.id.equals(existing.id)))
        .write(ContractPartiesCompanion(
      name: Value(name),
      contactId: Value(resolvedContactId),
      contact: Value(linkedContact.contact),
    ));
  }

  Future<int> _resolveContact(
    String rawName, {
    int? contactId,
    String? details,
  }) async {
    final name = rawName.trim();
    if (contactId != null) {
      final selected = await (_db.select(_db.contacts)
            ..where((contact) => contact.id.equals(contactId)))
          .getSingleOrNull();
      if (selected != null) return selected.id;
    }

    final normalizedName = name.toLowerCase();
    final contacts = await _db.select(_db.contacts).get();
    final existing = contacts.where(
      (contact) => contact.name.trim().toLowerCase() == normalizedName,
    );
    final trimmedDetails = details?.trim();
    if (existing.isNotEmpty) {
      final match = existing.first;
      if ((match.contact == null || match.contact!.trim().isEmpty) &&
          trimmedDetails != null &&
          trimmedDetails.isNotEmpty) {
        await (_db.update(_db.contacts)
              ..where((row) => row.id.equals(match.id)))
            .write(ContactsCompanion(contact: Value(trimmedDetails)));
      }
      return match.id;
    }

    return _db.into(_db.contacts).insert(
          ContactsCompanion.insert(
            name: name,
            contact: Value(
              trimmedDetails == null || trimmedDetails.isEmpty
                  ? null
                  : trimmedDetails,
            ),
          ),
        );
  }
}
