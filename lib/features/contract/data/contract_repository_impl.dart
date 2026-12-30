import 'package:dartz/dartz.dart';
import 'package:katib/core/errors/error_handler.dart';
import 'package:katib/core/errors/errors.dart';
import 'package:katib/data/database/app_database.dart';
import 'package:katib/features/contract/data/contract_local_source.dart';
import 'package:katib/features/contract/domain/contract_repository.dart';

class ContractRepositoryImpl implements ContractRepository {
  final ContractLocalSource _localSource;

  ContractRepositoryImpl(this._localSource);

  @override
  Future<Either<Failure, List<Contract>>> getContracts() {
    return ErrorHandler.handleFuture(() async {
      final contracts = await _localSource.getAllContracts();
      return Right(contracts);
    });
  }

  @override
  Future<Either<Failure, Contract>> getContractById(int id) {
    return ErrorHandler.handleFuture(() async {
      final contract = await _localSource.getContractById(id);
      return Right(contract);
    });
  }

  @override
  Future<Either<Failure, List<ContractParty>>> getParties(int contractId) {
    return ErrorHandler.handleFuture(() async {
      final parties = await _localSource.getParties(contractId);
      return Right(parties);
    });
  }

  @override
  Future<Either<Failure, int>> saveParty(ContractPartiesCompanion party) {
    return ErrorHandler.handleFuture(() async {
      final result = await _localSource.saveParty(party);
      return Right(result);
    });
  }

  @override
  Future<Either<Failure, int>> deleteParty(int id) {
    return ErrorHandler.handleFuture(() async {
      final result = await _localSource.deleteParty(id);
      return Right(result);
    });
  }

  @override
  Future<Either<Failure, int>> createContract(
    ContractsCompanion entry, {
    int? lenderContactId,
    int? borrowerContactId,
  }) {
    return ErrorHandler.handleFuture(() async {
      final id = await _localSource.insertContract(
        entry,
        lenderContactId: lenderContactId,
        borrowerContactId: borrowerContactId,
      );
      return Right(id);
    });
  }

  @override
  Future<Either<Failure, bool>> updateContract(
    Contract contract, {
    int? lenderContactId,
    int? borrowerContactId,
  }) {
    return ErrorHandler.handleFuture(() async {
      final result = await _localSource.updateContract(
        contract,
        lenderContactId: lenderContactId,
        borrowerContactId: borrowerContactId,
      );
      return Right(result);
    });
  }

  @override
  Future<Either<Failure, int>> deleteContract(
    int id, {
    bool deleteContacts = false,
  }) {
    return ErrorHandler.handleFuture(() async {
      final result = await _localSource.deleteContract(
        id,
        deleteContacts: deleteContacts,
      );
      return Right(result);
    });
  }
}
