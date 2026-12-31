import 'package:dartz/dartz.dart';
import 'package:katib/core/errors/errors.dart';
import 'package:katib/data/database/app_database.dart';
import 'package:katib/features/payments/domain/payments_repository.dart';

class GetAllPayments {
  final PaymentsRepository _repository;

  GetAllPayments(this._repository);

  Future<Either<Failure, List<(Payment, Contract)>>> call() =>
      _repository.getAllPayments();
}

class GetContractPayments {
  final PaymentsRepository _repository;

  GetContractPayments(this._repository);

  Future<Either<Failure, List<Payment>>> call(int contractId) =>
      _repository.getPaymentsForContract(contractId);
}

class RecordPayment {
  final PaymentsRepository _repository;

  RecordPayment(this._repository);

  Future<Either<Failure, int>> call({
    required int contractId,
    required double amount,
    required DateTime paymentDate,
    String? notes,
  }) => _repository.recordPayment(
    contractId: contractId,
    amount: amount,
    paymentDate: paymentDate,
    notes: notes,
  );
}

class DeletePayment {
  final PaymentsRepository _repository;

  DeletePayment(this._repository);

  Future<Either<Failure, bool>> call(int id) => _repository.deletePayment(id);
}
