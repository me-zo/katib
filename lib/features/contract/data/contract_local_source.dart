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

  Future<int> insertContract(ContractsCompanion entry) {
    return _db.into(_db.contracts).insert(entry);
  }

  Future<bool> updateContract(Contract contract) {
    return _db.update(_db.contracts).replace(contract);
  }

  Future<int> deleteContract(int id) {
    return (_db.delete(_db.contracts)..where((t) => t.id.equals(id))).go();
  }

  Future<int> deleteAllContracts() {
    return _db.delete(_db.contracts).go();
  }
}
