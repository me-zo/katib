import 'package:katib/app/localization/resources.dart';
import 'package:katib/core/common/widgets/material_card.dart';
import 'package:katib/core/helpers/common_helper.dart';
import 'package:katib/data/database/app_database.dart';
import 'package:katib/features/payments/presentation/payments_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class PaymentFormArguments {
  final Contract contract;
  final double remainingBalance;

  const PaymentFormArguments({
    required this.contract,
    required this.remainingBalance,
  });
}

class PaymentFormPage extends StatefulWidget {
  static const String routeName = '/payment-form';

  final Contract contract;
  final double remainingBalance;

  const PaymentFormPage({
    super.key,
    required this.contract,
    required this.remainingBalance,
  });

  @override
  State<PaymentFormPage> createState() => _PaymentFormPageState();
}

class _PaymentFormPageState extends State<PaymentFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _notesController;
  DateTime _paymentDate = DateTime.now();
  String? _dateError;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController();
    _notesController = TextEditingController();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _paymentDate.isAfter(today) ? today : _paymentDate,
      firstDate: DateTime(1900),
      lastDate: today,
    );
    if (picked != null) {
      setState(() {
        _paymentDate = picked;
        _dateError = null;
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final agreementDate =
        widget.contract.contractDate ?? widget.contract.createdDate;
    final today = DateTime.now();
    final paymentDay = DateTime(
      _paymentDate.year,
      _paymentDate.month,
      _paymentDate.day,
    );
    if (paymentDay.isBefore(
          DateTime(agreementDate.year, agreementDate.month, agreementDate.day),
        ) ||
        paymentDay.isAfter(DateTime(today.year, today.month, today.day))) {
      setState(() {
        _dateError = Resources.of(context)
            ?.translate('payments.validation.invalidDate');
      });
      return;
    }
    final succeeded = await context.read<PaymentsProvider>().recordPayment(
      contractId: widget.contract.id,
      amount: double.parse(_amountController.text.trim()),
      paymentDate: _paymentDate,
      notes: _notesController.text.trim(),
    );
    if (!mounted) return;
    if (succeeded) {
      CommonHelper.showSnackBar(context, 'payments.record.success');
      Navigator.of(context).pop(true);
    } else {
      CommonHelper.showSnackBar(
        context,
        context.read<PaymentsProvider>().errorMessage ??
            'payments.record.error',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final resources = Resources.of(context);
    final currency = widget.contract.currency;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          resources?.translate('payments.record.title') ?? 'Record Payment',
        ),
      ),
      body: Consumer<PaymentsProvider>(
        builder: (context, provider, _) => Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    MaterialCard(
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${widget.contract.lenderName} → ${widget.contract.borrowerName}',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${resources?.translate('payments.remaining') ?? 'Remaining balance'}: ${widget.remainingBalance.toStringAsFixed(2)} $currency',
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText:
                            resources?.translate('payments.amount') ?? 'Amount',
                        suffixText: currency,
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.payments_outlined),
                      ),
                      validator: (value) {
                        final amount = double.tryParse(value?.trim() ?? '');
                        if (amount == null || !amount.isFinite || amount <= 0) {
                          return resources?.translate(
                                'payments.validation.positive',
                              ) ??
                              'Enter an amount greater than zero';
                        }
                        if (amount - widget.remainingBalance > 0.000001) {
                          return resources?.translate(
                                'payments.validation.exceedsBalance',
                              ) ??
                              'Payment cannot exceed the remaining balance';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    InkWell(
                      onTap: _pickDate,
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText:
                              resources?.translate('payments.date') ??
                              'Payment date',
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.calendar_today),
                        ),
                        child: Text(CommonHelper.formatDate(_paymentDate)),
                      ),
                    ),
                    if (_dateError != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        _dateError!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _notesController,
                      minLines: 3,
                      maxLines: null,
                      decoration: InputDecoration(
                        labelText:
                            resources?.translate('payments.notes') ?? 'Notes',
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.notes),
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: provider.isBusy ? null : _save,
                      icon: const Icon(Icons.save_outlined),
                      label: Text(
                        resources?.translate('payments.record') ??
                            'Record payment',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (provider.isBusy)
              Container(
                color: Colors.black12,
                child: const Center(child: CircularProgressIndicator()),
              ),
          ],
        ),
      ),
    );
  }
}
