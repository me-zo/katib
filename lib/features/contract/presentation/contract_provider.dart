import 'package:drift/drift.dart';
import 'package:katib/core/common/base_provider.dart';
import 'package:katib/data/database/app_database.dart';
import 'package:katib/features/contract/domain/contract_use_cases.dart';

class ContractProvider extends BaseProvider {
  final GetContracts _getContracts;
  final GetContractById _getContractById;
  final GetContractParties _getContractParties;
  final SaveContractParty _saveContractParty;
  final DeleteContractParty _deleteContractParty;
  final CreateContract _createContract;
  final UpdateContract _updateContract;
  final DeleteContract _deleteContract;

  ContractProvider({
    required GetContracts getContracts,
    required GetContractById getContractById,
    required GetContractParties getContractParties,
    required SaveContractParty saveContractParty,
    required DeleteContractParty deleteContractParty,
    required CreateContract createContract,
    required UpdateContract updateContract,
    required DeleteContract deleteContract,
  })  : _getContracts = getContracts,
        _getContractById = getContractById,
        _getContractParties = getContractParties,
        _saveContractParty = saveContractParty,
        _deleteContractParty = deleteContractParty,
        _createContract = createContract,
        _updateContract = updateContract,
        _deleteContract = deleteContract;

  List<Contract> _contracts = [];
  List<Contract> get contracts => _contracts;

  Contract? _selectedContract;
  Contract? get selectedContract => _selectedContract;

  List<ContractParty> _parties = [];
  List<ContractParty> get parties => _parties;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> loadContracts() async {
    setBusy();
    _errorMessage = null;

    final result = await _getContracts();
    result.fold(
      (failure) => _errorMessage = failure.message,
      (data) => _contracts = data,
    );

    setIdle();
  }

  Future<void> loadContractById(int id) async {
    setBusy();
    _errorMessage = null;

    final result = await _getContractById(id);
    result.fold(
      (failure) => _errorMessage = failure.message,
      (data) => _selectedContract = data,
    );

    setIdle();
  }

  Future<void> loadParties(int contractId) async {
    setBusy();
    _errorMessage = null;

    final result = await _getContractParties(contractId);
    result.fold(
      (failure) => _errorMessage = failure.message,
      (data) => _parties = data,
    );

    setIdle();
  }

  Future<bool> saveParty({
    int? id,
    required int contractId,
    required String role,
    required String name,
    int? contactId,
    String? contact,
    String? relationship,
    String? representedRole,
  }) async {
    setBusy();
    _errorMessage = null;
    var success = false;

    final result = await _saveContractParty(
      ContractPartiesCompanion(
        id: id == null ? const Value.absent() : Value(id),
        contractId: Value(contractId),
        contactId: Value(contactId),
        role: Value(role),
        name: Value(name),
        contact: Value(contact == null || contact.isEmpty ? null : contact),
        relationship: Value(
            relationship == null || relationship.isEmpty ? null : relationship),
        representedRole: Value(
          representedRole == null || representedRole.isEmpty
              ? null
              : representedRole,
        ),
      ),
    );
    result.fold(
      (failure) => _errorMessage = failure.message,
      (_) => success = true,
    );

    if (success) await loadParties(contractId);
    setIdle();
    return success;
  }

  Future<bool> deleteParty(int id, int contractId) async {
    setBusy();
    _errorMessage = null;
    var success = false;

    final result = await _deleteContractParty(id);
    result.fold(
      (failure) => _errorMessage = failure.message,
      (_) => success = true,
    );

    if (success) await loadParties(contractId);
    setIdle();
    return success;
  }

  Future<bool> createContract(
    ContractsCompanion entry, {
    int? lenderContactId,
    int? borrowerContactId,
  }) async {
    setBusy();
    _errorMessage = null;
    var success = false;

    final result = await _createContract(
      entry,
      lenderContactId: lenderContactId,
      borrowerContactId: borrowerContactId,
    );
    result.fold(
      (failure) => _errorMessage = failure.message,
      (_) => success = true,
    );

    if (success) await loadContracts();
    setIdle();
    return success;
  }

  Future<bool> updateContract(
    Contract contract, {
    int? lenderContactId,
    int? borrowerContactId,
  }) async {
    setBusy();
    _errorMessage = null;
    var success = false;

    final result = await _updateContract(
      contract,
      lenderContactId: lenderContactId,
      borrowerContactId: borrowerContactId,
    );
    result.fold(
      (failure) => _errorMessage = failure.message,
      (_) => success = true,
    );

    if (success) await loadContracts();
    setIdle();
    return success;
  }

  Future<bool> deleteContract(int id, {bool deleteContacts = false}) async {
    setBusy();
    _errorMessage = null;
    var success = false;

    final result = await _deleteContract(id, deleteContacts: deleteContacts);
    result.fold(
      (failure) => _errorMessage = failure.message,
      (_) => success = true,
    );

    if (success) await loadContracts();
    setIdle();
    return success;
  }
}
