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

// ─── Create Contract ─────────────────────────────────────────────────

class CreateContract {
  final ContractRepository _repository;

  CreateContract(this._repository);

  Future<Either<Failure, int>> call(ContractsCompanion entry) {
    return _repository.createContract(entry);
  }
}

// ─── Update Contract ─────────────────────────────────────────────────

class UpdateContract {
  final ContractRepository _repository;

  UpdateContract(this._repository);

  Future<Either<Failure, bool>> call(Contract contract) {
    return _repository.updateContract(contract);
  }
}

// ─── Delete Contract ─────────────────────────────────────────────────

class DeleteContract {
  final ContractRepository _repository;

  DeleteContract(this._repository);

  Future<Either<Failure, int>> call(int id) {
    return _repository.deleteContract(id);
  }
}

class DeleteAllContracts {
  final ContractRepository _repository;

  DeleteAllContracts(this._repository);

  Future<Either<Failure, int>> call() {
    return _repository.deleteAllContracts();
  }
}
