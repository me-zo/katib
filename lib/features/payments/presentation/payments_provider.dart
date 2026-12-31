import 'package:katib/core/common/base_provider.dart';
import 'package:katib/data/database/app_database.dart';
import 'package:katib/features/payments/domain/payments_use_cases.dart';

class PaymentsProvider extends BaseProvider {
  final GetAllPayments _getAllPayments;
  final GetContractPayments _getContractPayments;
  final RecordPayment _recordPayment;
  final DeletePayment _deletePayment;

  PaymentsProvider({
    required GetAllPayments getAllPayments,
    required GetContractPayments getContractPayments,
    required RecordPayment recordPayment,
    required DeletePayment deletePayment,
  }) : _getAllPayments = getAllPayments,
       _getContractPayments = getContractPayments,
       _recordPayment = recordPayment,
       _deletePayment = deletePayment;

  List<(Payment, Contract)> _history = [];
  List<(Payment, Contract)> get history => _history;

  List<Payment> _contractPayments = [];
  List<Payment> get contractPayments => _contractPayments;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> loadHistory() async {
    setBusy();
    _errorMessage = null;
    final result = await _getAllPayments();
    result.fold(
      (failure) => _errorMessage = failure.message,
      (payments) => _history = payments,
    );
    setIdle();
  }

  Future<void> loadContractPayments(int contractId) async {
    setBusy();
    _errorMessage = null;
    _contractPayments = [];
    final result = await _getContractPayments(contractId);
    result.fold(
      (failure) => _errorMessage = failure.message,
      (payments) => _contractPayments = payments,
    );
    setIdle();
  }

  Future<bool> recordPayment({
    required int contractId,
    required double amount,
    required DateTime paymentDate,
    String? notes,
  }) async {
    setBusy();
    _errorMessage = null;
    var succeeded = false;
    final result = await _recordPayment(
      contractId: contractId,
      amount: amount,
      paymentDate: paymentDate,
      notes: notes,
    );
    result.fold(
      (failure) => _errorMessage = failure.message,
      (_) => succeeded = true,
    );
    if (succeeded) await loadContractPayments(contractId);
    setIdle();
    return succeeded;
  }

  Future<bool> deletePayment(int id, {int? contractId}) async {
    setBusy();
    _errorMessage = null;
    var succeeded = false;
    final result = await _deletePayment(id);
    result.fold(
      (failure) => _errorMessage = failure.message,
      (deleted) => succeeded = deleted,
    );
    if (succeeded) {
      await loadHistory();
      if (contractId != null) await loadContractPayments(contractId);
    }
    setIdle();
    return succeeded;
  }
}
