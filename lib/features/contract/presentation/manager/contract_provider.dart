import 'package:katib/core/common/base_provider.dart';
import 'package:katib/data/database/app_database.dart';
import 'package:katib/features/contract/domain/contract_use_cases.dart';

class ContractProvider extends BaseProvider {
  final GetContracts _getContracts;
  final GetContractById _getContractById;
  final CreateContract _createContract;
  final UpdateContract _updateContract;
  final DeleteContract _deleteContract;
  final DeleteAllContracts _deleteAllContracts;

  ContractProvider({
    required GetContracts getContracts,
    required GetContractById getContractById,
    required CreateContract createContract,
    required UpdateContract updateContract,
    required DeleteContract deleteContract,
    required DeleteAllContracts deleteAllContracts,
  })  : _getContracts = getContracts,
        _getContractById = getContractById,
        _createContract = createContract,
        _updateContract = updateContract,
        _deleteContract = deleteContract,
        _deleteAllContracts = deleteAllContracts;

  // ─── State ───────────────────────────────────────────────────────────

  List<Contract> _contracts = [];
  List<Contract> get contracts => _contracts;

  Contract? _selectedContract;
  Contract? get selectedContract => _selectedContract;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  // ─── Load All Contracts ──────────────────────────────────────────────

  Future<void> loadContracts() async {
    setBusy();
    _errorMessage = null;

    final result = await _getContracts();
    result.fold(
      (failure) {
        _errorMessage = failure.message;
      },
      (data) {
        _contracts = data;
      },
    );

    setIdle();
  }

  // ─── Load Single Contract ────────────────────────────────────────────

  Future<void> loadContractById(int id) async {
    setBusy();
    _errorMessage = null;

    final result = await _getContractById(id);
    result.fold(
      (failure) {
        _errorMessage = failure.message;
      },
      (data) {
        _selectedContract = data;
      },
    );

    setIdle();
  }

  // ─── Create ──────────────────────────────────────────────────────────

  Future<bool> createContract(ContractsCompanion entry) async {
    setBusy();
    _errorMessage = null;

    final result = await _createContract(entry);
    bool success = false;

    result.fold(
      (failure) {
        _errorMessage = failure.message;
      },
      (_) {
        success = true;
      },
    );

    if (success) await loadContracts();
    setIdle();
    return success;
  }

  // ─── Update ──────────────────────────────────────────────────────────

  Future<bool> updateContract(Contract contract) async {
    setBusy();
    _errorMessage = null;

    final result = await _updateContract(contract);
    bool success = false;

    result.fold(
      (failure) {
        _errorMessage = failure.message;
      },
      (_) {
        success = true;
      },
    );

    if (success) await loadContracts();
    setIdle();
    return success;
  }

  // ─── Delete ──────────────────────────────────────────────────────────

  Future<bool> deleteContract(int id) async {
    setBusy();
    _errorMessage = null;

    final result = await _deleteContract(id);
    bool success = false;

    result.fold(
      (failure) {
        _errorMessage = failure.message;
      },
      (_) {
        success = true;
      },
    );

    if (success) await loadContracts();
    setIdle();
    return success;
  }

  Future<bool> resetDatabase() async {
    setBusy();
    _errorMessage = null;

    final result = await _deleteAllContracts();
    var success = false;

    result.fold(
      (failure) {
        _errorMessage = failure.message;
      },
      (_) {
        _contracts = [];
        _selectedContract = null;
        success = true;
      },
    );

    setIdle();
    return success;
  }
}
