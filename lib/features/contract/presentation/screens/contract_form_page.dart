import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:katib/core/exports.dart';
import 'package:katib/core/helpers/common_helper.dart';
import 'package:katib/data/database/app_database.dart';
import 'package:katib/features/contract/presentation/manager/contract_provider.dart';
import 'package:provider/provider.dart';

class ContractFormPage extends StatefulWidget {
  static const String routeName = '/contract-form';

  /// Pass an existing [Contract] to edit; null to create a new one.
  final Contract? contract;

  const ContractFormPage({super.key, this.contract});

  @override
  State<ContractFormPage> createState() => _ContractFormPageState();
}

class _ContractFormPageState extends State<ContractFormPage> {
  final _formKey = GlobalKey<FormState>();

  late String _type;
  late TextEditingController _amountController;
  late TextEditingController _currencyController;
  late TextEditingController _purposeController;
  late TextEditingController _lenderNameController;
  late TextEditingController _borrowerNameController;
  late TextEditingController _guardianNameController;
  late TextEditingController _notesController;
  DateTime? _dueDate;

  bool get _isEditing => widget.contract != null;

  @override
  void initState() {
    super.initState();
    final c = widget.contract;
    _type = c?.type ?? 'deferred';
    _amountController = TextEditingController(text: c?.amount.toString() ?? '');
    _currencyController = TextEditingController(text: c?.currency ?? 'SAR');
    _purposeController = TextEditingController(text: c?.purpose ?? '');
    _lenderNameController = TextEditingController(text: c?.lenderName ?? '');
    _borrowerNameController = TextEditingController(text: c?.borrowerName ?? '');
    _guardianNameController = TextEditingController(text: c?.guardianName ?? '');
    _notesController = TextEditingController(text: c?.notes ?? '');
    _dueDate = c?.dueDate;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _currencyController.dispose();
    _purposeController.dispose();
    _lenderNameController.dispose();
    _borrowerNameController.dispose();
    _guardianNameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  // ─── Save ────────────────────────────────────────────────────────────

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<ContractProvider>();
    bool success;

    if (_isEditing) {
      final updated = widget.contract!.copyWith(
        type: _type,
        amount: double.parse(_amountController.text.trim()),
        currency: _currencyController.text.trim(),
        purpose: Value(_purposeController.text.trim().isEmpty
            ? null
            : _purposeController.text.trim()),
        dueDate: Value(_dueDate),
        lenderName: _lenderNameController.text.trim(),
        borrowerName: _borrowerNameController.text.trim(),
        guardianName: Value(_guardianNameController.text.trim().isEmpty
            ? null
            : _guardianNameController.text.trim()),
        notes: Value(_notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim()),
      );
      success = await provider.updateContract(updated);
    } else {
      final entry = ContractsCompanion.insert(
        type: _type,
        amount: double.parse(_amountController.text.trim()),
        currency: Value(_currencyController.text.trim()),
        purpose: Value(_purposeController.text.trim().isEmpty
            ? null
            : _purposeController.text.trim()),
        dueDate: Value(_dueDate),
        status: const Value('draft'),
        lenderName: _lenderNameController.text.trim(),
        borrowerName: _borrowerNameController.text.trim(),
        guardianName: Value(_guardianNameController.text.trim().isEmpty
            ? null
            : _guardianNameController.text.trim()),
        notes: Value(_notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim()),
      );
      success = await provider.createContract(entry);
    }

    if (success && mounted) {
      CommonHelper.showSnackBar(
        context,
        _isEditing ? 'contract.update.success' : 'contract.create.success',
      );
      Navigator.of(context).pop(true);
    } else if (mounted) {
      CommonHelper.showSnackBar(
        context,
        _isEditing ? 'contract.update.error' : 'contract.create.error',
      );
    }
  }

  // ─── Date Picker ─────────────────────────────────────────────────────

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: now,
      lastDate: DateTime(now.year + 50),
    );
    if (picked != null) {
      setState(() => _dueDate = picked);
    }
  }

  // ─── Build ───────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final resources = Resources.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing
              ? (resources?.translate('contract.form.editTitle') ?? 'Edit Contract')
              : (resources?.translate('contract.form.createTitle') ?? 'New Contract'),
        ),
      ),
      body: Consumer<ContractProvider>(
        builder: (context, provider, _) {
          return Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // ─── Type ──
                      Text(
                        resources?.translate('contract.type') ?? 'Type',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      SegmentedButton<String>(
                        segments: [
                          ButtonSegment(
                            value: 'deferred',
                            label: Text(
                              resources?.translate('contract.type.deferred') ??
                                  'Deferred',
                            ),
                            icon: const Icon(Icons.schedule),
                          ),
                          ButtonSegment(
                            value: 'immediate',
                            label: Text(
                              resources?.translate('contract.type.immediate') ??
                                  'Immediate',
                            ),
                            icon: const Icon(Icons.flash_on),
                          ),
                        ],
                        selected: {_type},
                        onSelectionChanged: (selected) {
                          setState(() => _type = selected.first);
                        },
                      ),
                      const SizedBox(height: 20),

                      // ─── Amount + Currency ──
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: TextFormField(
                              controller: _amountController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(decimal: true),
                              decoration: InputDecoration(
                                labelText:
                                    resources?.translate('contract.amount') ?? 'Amount',
                                border: const OutlineInputBorder(),
                                prefixIcon: const Icon(Icons.attach_money),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return resources?.translate('contract.validation.required') ??
                                      'Required';
                                }
                                if (double.tryParse(value.trim()) == null) {
                                  return resources?.translate('contract.validation.invalidNumber') ??
                                      'Enter a valid number';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _currencyController,
                              decoration: InputDecoration(
                                labelText:
                                    resources?.translate('contract.currency') ??
                                        'Currency',
                                border: const OutlineInputBorder(),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return resources?.translate('contract.validation.required') ??
                                      'Required';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // ─── Purpose ──
                      TextFormField(
                        controller: _purposeController,
                        decoration: InputDecoration(
                          labelText:
                              resources?.translate('contract.purpose') ?? 'Purpose',
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.description_outlined),
                        ),
                        maxLines: 2,
                      ),
                      const SizedBox(height: 16),

                      // ─── Due Date ──
                      InkWell(
                        onTap: _pickDueDate,
                        borderRadius: BorderRadius.circular(8),
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText:
                                resources?.translate('contract.dueDate') ?? 'Due Date',
                            border: const OutlineInputBorder(),
                            prefixIcon: const Icon(Icons.calendar_today),
                            suffixIcon: _dueDate != null
                                ? IconButton(
                                    icon: const Icon(Icons.clear),
                                    onPressed: () => setState(() => _dueDate = null),
                                  )
                                : null,
                          ),
                          child: Text(
                            _dueDate != null
                                ? '${_dueDate!.year}-${_dueDate!.month.toString().padLeft(2, '0')}-${_dueDate!.day.toString().padLeft(2, '0')}'
                                : (resources?.translate('contract.dueDate.select') ??
                                    'Select due date (optional)'),
                            style: TextStyle(
                              color: _dueDate != null ? null : Colors.grey,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // ─── Section: Parties ──
                      Text(
                        resources?.translate('contract.detail.parties') ?? 'Parties',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 12),

                      // ─── Lender ──
                      TextFormField(
                        controller: _lenderNameController,
                        decoration: InputDecoration(
                          labelText:
                              resources?.translate('contract.lender') ?? 'Lender Name',
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.person_outline),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return resources?.translate('contract.validation.required') ??
                                'Required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // ─── Borrower ──
                      TextFormField(
                        controller: _borrowerNameController,
                        decoration: InputDecoration(
                          labelText: resources?.translate('contract.borrower') ??
                              'Borrower Name',
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.person),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return resources?.translate('contract.validation.required') ??
                                'Required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // ─── Guardian ──
                      TextFormField(
                        controller: _guardianNameController,
                        decoration: InputDecoration(
                          labelText: resources?.translate('contract.guardian') ??
                              'Guardian Name (optional)',
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.shield_outlined),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // ─── Notes ──
                      TextFormField(
                        controller: _notesController,
                        decoration: InputDecoration(
                          labelText:
                              resources?.translate('contract.notes') ?? 'Notes',
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.notes),
                        ),
                        maxLines: 3,
                      ),
                      const SizedBox(height: 32),

                      // ─── Submit ──
                      FilledButton.icon(
                        onPressed: provider.isBusy ? null : _save,
                        icon: Icon(_isEditing ? Icons.save : Icons.add),
                        label: Text(
                          _isEditing
                              ? (resources?.translate('contract.form.save') ?? 'Save')
                              : (resources?.translate('contract.form.create') ??
                                  'Create Contract'),
                        ),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),

              // ── Loading Overlay ──
              if (provider.isBusy)
                Container(
                  color: Colors.black12,
                  child: const Center(child: CircularProgressIndicator()),
                ),
            ],
          );
        },
      ),
    );
  }
}


