import 'package:dartz/dartz.dart';
import 'package:katib/core/errors/errors.dart';
import 'package:katib/data/database/app_database.dart';

abstract class ContractRepository {
  Future<Either<Failure, List<Contract>>> getContracts();
  Future<Either<Failure, Contract>> getContractById(int id);
  Future<Either<Failure, int>> createContract(ContractsCompanion entry);
  Future<Either<Failure, bool>> updateContract(Contract contract);
  Future<Either<Failure, int>> deleteContract(int id);
  Future<Either<Failure, int>> deleteAllContracts();
}
