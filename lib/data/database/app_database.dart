import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

/// Contracts table — the core entity of Katib
class Contracts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get type => text()(); // 'deferred' or 'immediate'
  RealColumn get amount => real()();
  TextColumn get currency => text().withDefault(const Constant('SAR'))();
  TextColumn get purpose => text().nullable()();
  DateTimeColumn get createdDate =>
      dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get contractDate => dateTime().nullable()();
  DateTimeColumn get dueDate => dateTime().nullable()();
  TextColumn get status => text().withDefault(const Constant('draft'))();
  TextColumn get lenderName => text()();
  TextColumn get borrowerName => text()();
  TextColumn get guardianName => text().nullable()();
  TextColumn get notes => text().nullable()();
}

@TableIndex(
  name: 'payments_contract_date_idx',
  columns: {#contractId, #paymentDate},
)
class Payments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get contractId =>
      integer().references(Contracts, #id, onDelete: KeyAction.cascade)();
  RealColumn get amount => real()();
  DateTimeColumn get paymentDate => dateTime()();
  DateTimeColumn get recordedAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get notes => text().nullable()();
}

class ContractParties extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get contractId =>
      integer().references(Contracts, #id, onDelete: KeyAction.cascade)();
  IntColumn get contactId => integer().nullable().references(
    Contacts,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get role => text()();
  TextColumn get name => text()();
  TextColumn get contact => text().nullable()();
  TextColumn get relationship => text().nullable()();
  TextColumn get representedRole => text().nullable()();
}

class Contacts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get contact => text().nullable()();
}

@DriftDatabase(tables: [Contracts, ContractParties, Contacts, Payments])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
    onUpgrade: (m, from, to) async {
      if (from < 3) {
        await m.createTable(contacts);
      }
      if (from < 2) {
        await m.createTable(contractParties);
        await customStatement('''
              INSERT INTO contract_parties
                (contract_id, role, name, represented_role)
              SELECT id, 'lender', lender_name, NULL FROM contracts
              UNION ALL
              SELECT id, 'borrower', borrower_name, NULL FROM contracts
              UNION ALL
              SELECT id, 'guardian', guardian_name, 'borrower'
              FROM contracts
              WHERE guardian_name IS NOT NULL AND TRIM(guardian_name) != ''
            ''');
      }
      if (from < 4) {
        await m.addColumn(contracts, contracts.contractDate);
        await customStatement(
          'UPDATE contracts SET contract_date = created_date',
        );
        await m.createTable(payments);
      }
      if (from < 3) {
        if (from >= 2) {
          await m.addColumn(contractParties, contractParties.contactId);
        }
        await customStatement('''
              INSERT INTO contacts (name, contact)
              SELECT DISTINCT name, contact FROM contract_parties
            ''');
        await customStatement('''
              UPDATE contract_parties
              SET contact_id = (
                SELECT id FROM contacts
                WHERE contacts.name = contract_parties.name
                  AND contacts.contact IS contract_parties.contact
                LIMIT 1
              )
            ''');
      }
    },
  );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'katib.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
