import 'package:dartz/dartz.dart';
import 'package:katib/core/errors/errors.dart';
import 'package:katib/data/database/app_database.dart';

abstract class ContractRepository {
  Future<Either<Failure, List<Contract>>> getContracts();
  Future<Either<Failure, Contract>> getContractById(int id);
  Future<Either<Failure, List<ContractParty>>> getParties(int contractId);
  Future<Either<Failure, int>> saveParty(ContractPartiesCompanion party);
  Future<Either<Failure, int>> deleteParty(int id);
  Future<Either<Failure, int>> createContract(
    ContractsCompanion entry, {
    int? lenderContactId,
    int? borrowerContactId,
  });
  Future<Either<Failure, bool>> updateContract(
    Contract contract, {
    int? lenderContactId,
    int? borrowerContactId,
  });
  Future<Either<Failure, int>> deleteContract(
    int id, {
    bool deleteContacts = false,
  });
}
