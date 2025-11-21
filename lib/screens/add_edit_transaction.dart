import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../models/transaction_model.dart';
import '../models/category_model.dart';

class AddEditTransactionScreen extends StatefulWidget {
  final TransactionModel? editing;
  const AddEditTransactionScreen({super.key, this.editing});

  @override
  State<AddEditTransactionScreen> createState() =>
      _AddEditTransactionScreenState();
}

class _AddEditTransactionScreenState extends State<AddEditTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  String _type = 'expense';
  final _amountCtrl = TextEditingController();
  String? _categoryId;
  DateTime _date = DateTime.now();
  final _notesCtrl = TextEditingController();

  Box<CategoryModel> get catBox => Hive.box<CategoryModel>('categoriesBox');
  Box<TransactionModel> get txBox =>
      Hive.box<TransactionModel>('transactionsBox');

  @override
  void initState() {
    super.initState();
    if (widget.editing != null) {
      final e = widget.editing!;
      _type = e.type;
      _amountCtrl.text = e.amount.toString();
      _categoryId = e.categoryId;
      _date = e.date;
      _notesCtrl.text = e.notes ?? '';
    } else {
      if (catBox.isNotEmpty) _categoryId = catBox.values.first.id;
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final amount = double.tryParse(_amountCtrl.text) ?? 0.0;
    if (widget.editing != null) {
      final e = widget.editing!;
      e.type = _type;
      e.amount = amount;
      e.categoryId = _categoryId ?? '';
      e.date = _date;
      e.notes = _notesCtrl.text;
      e.save();
    } else {
      final id = const Uuid().v4();
      final tx = TransactionModel(
        id: id,
        type: _type,
        amount: amount,
        categoryId: _categoryId ?? '',
        date: _date,
        notes: _notesCtrl.text.isEmpty ? null : _notesCtrl.text,
      );
      txBox.add(tx);
    }
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final r = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (r != null) setState(() => _date = r);
  }

  @override
  Widget build(BuildContext context) {
    final cats = catBox.values.toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.editing == null ? 'Add Transaction' : 'Edit Transaction',
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              ToggleButtons(
                isSelected: [_type == 'income', _type == 'expense'],
                onPressed: (i) =>
                    setState(() => _type = i == 0 ? 'income' : 'expense'),
                children: const [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text('Income'),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text('Expense'),
                  ),
                ],
              ),
              TextFormField(
                controller: _amountCtrl,
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Amount'),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Enter amount' : null,
              ),
              DropdownButtonFormField<String>(
                value: _categoryId,
                items: cats
                    .map(
                      (c) => DropdownMenuItem(value: c.id, child: Text(c.name)),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _categoryId = v),
                decoration: const InputDecoration(labelText: 'Category'),
              ),
              Row(
                children: [
                  Text('Date: ${_date.toLocal().toString().split(' ')[0]}'),
                  TextButton(onPressed: _pickDate, child: const Text('Pick')),
                ],
              ),
              TextFormField(
                controller: _notesCtrl,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(onPressed: _save, child: const Text('Save')),
            ],
          ),
        ),
      ),
    );
  }
}
