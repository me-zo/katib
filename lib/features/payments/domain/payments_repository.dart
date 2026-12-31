import 'package:dartz/dartz.dart';
import 'package:katib/core/errors/errors.dart';
import 'package:katib/data/database/app_database.dart';

abstract class PaymentsRepository {
  Future<Either<Failure, List<(Payment, Contract)>>> getAllPayments();
  Future<Either<Failure, List<Payment>>> getPaymentsForContract(int contractId);
  Future<Either<Failure, int>> recordPayment({
    required int contractId,
    required double amount,
    required DateTime paymentDate,
    String? notes,
  });
  Future<Either<Failure, bool>> deletePayment(int id);
}
