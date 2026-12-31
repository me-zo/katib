import 'package:drift/drift.dart';
import 'package:katib/data/database/app_database.dart';

class PaymentsLocalSource {
  final AppDatabase _db;

  PaymentsLocalSource(this._db);

  Future<List<(Payment, Contract)>> getAllPayments() async {
    final query =
        _db.select(_db.payments).join([
          innerJoin(
            _db.contracts,
            _db.contracts.id.equalsExp(_db.payments.contractId),
          ),
        ])..orderBy([
          OrderingTerm(
            expression: _db.payments.paymentDate,
            mode: OrderingMode.desc,
          ),
          OrderingTerm(expression: _db.payments.id, mode: OrderingMode.desc),
        ]);
    final rows = await query.get();
    return rows
        .map(
          (row) => (row.readTable(_db.payments), row.readTable(_db.contracts)),
        )
        .toList();
  }

  Future<List<Payment>> getPaymentsForContract(int contractId) {
    return (_db.select(_db.payments)
          ..where((payment) => payment.contractId.equals(contractId))
          ..orderBy([
            (payment) => OrderingTerm(
              expression: payment.paymentDate,
              mode: OrderingMode.desc,
            ),
            (payment) =>
                OrderingTerm(expression: payment.id, mode: OrderingMode.desc),
          ]))
        .get();
  }

  Future<int> recordPayment({
    required int contractId,
    required double amount,
    required DateTime paymentDate,
    String? notes,
  }) {
    return _db.transaction(() async {
      final contract = await (_db.select(
        _db.contracts,
      )..where((row) => row.id.equals(contractId))).getSingle();
      final today = _dateOnly(DateTime.now());
      final agreementDate = contract.contractDate ?? contract.createdDate;
      if (_dateOnly(paymentDate).isBefore(_dateOnly(agreementDate)) ||
          _dateOnly(paymentDate).isAfter(today)) {
        throw ArgumentError(
          'Payment date must be between the agreement date and today.',
        );
      }
      final existingPayments = await (_db.select(
        _db.payments,
      )..where((payment) => payment.contractId.equals(contractId))).get();
      final paid = existingPayments.fold<double>(
        0,
        (total, payment) => total + payment.amount,
      );
      final remaining = contract.amount - paid;
      if (!amount.isFinite || amount <= 0 || amount - remaining > 0.000001) {
        throw ArgumentError(
          'Payment must be positive and no greater than the balance.',
        );
      }

      final id = await _db
          .into(_db.payments)
          .insert(
            PaymentsCompanion.insert(
              contractId: contractId,
              amount: amount,
              paymentDate: paymentDate,
              notes: Value(
                notes == null || notes.trim().isEmpty ? null : notes.trim(),
              ),
            ),
          );
      final isSettled = paid + amount >= contract.amount - 0.000001;
      await (_db.update(
        _db.contracts,
      )..where((row) => row.id.equals(contractId))).write(
        ContractsCompanion(
          status: Value(isSettled ? 'settled' : _unsettledStatus(contract)),
        ),
      );
      return id;
    });
  }

  Future<bool> deletePayment(int id) {
    return _db.transaction(() async {
      final payment = await (_db.select(
        _db.payments,
      )..where((row) => row.id.equals(id))).getSingleOrNull();
      if (payment == null) return false;

      await (_db.delete(_db.payments)..where((row) => row.id.equals(id))).go();
      final contract = await (_db.select(
        _db.contracts,
      )..where((row) => row.id.equals(payment.contractId))).getSingleOrNull();
      if (contract != null) {
        final payments = await (_db.select(
          _db.payments,
        )..where((row) => row.contractId.equals(contract.id))).get();
        final paid = payments.fold<double>(
          0,
          (total, row) => total + row.amount,
        );
        final settled = paid >= contract.amount - 0.000001;
        await (_db.update(
          _db.contracts,
        )..where((row) => row.id.equals(contract.id))).write(
          ContractsCompanion(
            status: Value(settled ? 'settled' : _unsettledStatus(contract)),
          ),
        );
      }
      return true;
    });
  }

  String _unsettledStatus(Contract contract) {
    final dueDate = contract.dueDate;
    if (dueDate != null &&
        _dateOnly(dueDate).isBefore(_dateOnly(DateTime.now()))) {
      return 'overdue';
    }
    return 'active';
  }

  DateTime _dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);
}
