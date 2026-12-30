import 'package:dartz/dartz.dart';
import 'package:katib/core/errors/errors.dart';
import 'package:katib/data/database/app_database.dart';
import 'package:katib/features/contract/domain/contract_repository.dart';

// ─── Get All Contracts ───────────────────────────────────────────────

class GetContracts {
  final ContractRepository _repository;

  GetContracts(this._repository);

  Future<Either<Failure, List<Contract>>> call() {
    return _repository.getContracts();
  }
}

// ─── Get Contract By Id ──────────────────────────────────────────────

class GetContractById {
  final ContractRepository _repository;

  GetContractById(this._repository);

  Future<Either<Failure, Contract>> call(int id) {
    return _repository.getContractById(id);
  }
}

class GetContractParties {
  final ContractRepository _repository;

  GetContractParties(this._repository);

  Future<Either<Failure, List<ContractParty>>> call(int contractId) {
    return _repository.getParties(contractId);
  }
}

class SaveContractParty {
  final ContractRepository _repository;

  SaveContractParty(this._repository);

  Future<Either<Failure, int>> call(ContractPartiesCompanion party) {
    return _repository.saveParty(party);
  }
}

class DeleteContractParty {
  final ContractRepository _repository;

  DeleteContractParty(this._repository);

  Future<Either<Failure, int>> call(int id) {
    return _repository.deleteParty(id);
  }
}

// ─── Create Contract ─────────────────────────────────────────────────

class CreateContract {
  final ContractRepository _repository;

  CreateContract(this._repository);

  Future<Either<Failure, int>> call(
    ContractsCompanion entry, {
    int? lenderContactId,
    int? borrowerContactId,
  }) {
    return _repository.createContract(
      entry,
      lenderContactId: lenderContactId,
      borrowerContactId: borrowerContactId,
    );
  }
}

// ─── Update Contract ─────────────────────────────────────────────────

class UpdateContract {
  final ContractRepository _repository;

  UpdateContract(this._repository);

  Future<Either<Failure, bool>> call(
    Contract contract, {
    int? lenderContactId,
    int? borrowerContactId,
  }) {
    return _repository.updateContract(
      contract,
      lenderContactId: lenderContactId,
      borrowerContactId: borrowerContactId,
    );
  }
}

// ─── Delete Contract ─────────────────────────────────────────────────

class DeleteContract {
  final ContractRepository _repository;

  DeleteContract(this._repository);

  Future<Either<Failure, int>> call(
    int id, {
    bool deleteContacts = false,
  }) {
    return _repository.deleteContract(id, deleteContacts: deleteContacts);
  }
}
