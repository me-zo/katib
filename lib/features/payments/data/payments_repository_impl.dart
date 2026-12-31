import 'package:dartz/dartz.dart';
import 'package:katib/core/errors/error_handler.dart';
import 'package:katib/core/errors/errors.dart';
import 'package:katib/data/database/app_database.dart';
import 'package:katib/features/payments/data/payments_local_source.dart';
import 'package:katib/features/payments/domain/payments_repository.dart';

class PaymentsRepositoryImpl implements PaymentsRepository {
  final PaymentsLocalSource _localSource;

  PaymentsRepositoryImpl(this._localSource);

  @override
  Future<Either<Failure, List<(Payment, Contract)>>> getAllPayments() {
    return ErrorHandler.handleFuture(
      () async => Right(await _localSource.getAllPayments()),
    );
  }

  @override
  Future<Either<Failure, List<Payment>>> getPaymentsForContract(
    int contractId,
  ) {
    return ErrorHandler.handleFuture(
      () async => Right(await _localSource.getPaymentsForContract(contractId)),
    );
  }

  @override
  Future<Either<Failure, int>> recordPayment({
    required int contractId,
    required double amount,
    required DateTime paymentDate,
    String? notes,
  }) {
    return ErrorHandler.handleFuture(
      () async => Right(
        await _localSource.recordPayment(
          contractId: contractId,
          amount: amount,
          paymentDate: paymentDate,
          notes: notes,
        ),
      ),
    );
  }

  @override
  Future<Either<Failure, bool>> deletePayment(int id) {
    return ErrorHandler.handleFuture(
      () async => Right(await _localSource.deletePayment(id)),
    );
  }
}
