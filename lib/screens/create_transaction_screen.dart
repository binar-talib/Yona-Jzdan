import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/category.dart' as cat;
import '../models/transaction.dart' as trans;
import '../providers/transaction_provider.dart';

class CreateTransactionScreen extends StatefulWidget {
  static const routeName = '/create_transaction';
  const CreateTransactionScreen({super.key});

  @override
  _CreateTransactionScreenState createState() =>
      _CreateTransactionScreenState();
}

class _CreateTransactionScreenState extends State<CreateTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  cat.Category? _selectedCategory;
  trans.TransactionType _selectedType = trans.TransactionType.expense;

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _saveTransaction(BuildContext context) {
    // Use null check instead of !
    if (_formKey.currentState?.validate() ?? false) {
      final transactionProvider =
          Provider.of<TransactionProvider>(context, listen: false);

      // No need for ! on _selectedCategory because validator ensures it's not null
      if (_selectedCategory != null) {
         final transaction = trans.Transaction(
          id: const Uuid().v4(),
          title: _titleController.text,
          amount: double.parse(_amountController.text),
          date: _selectedDate,
          category: _selectedCategory!.name, // Keep ! here as it's inside the check
          type: _selectedType,
          description: _descriptionController.text,
        );
        transactionProvider.addTransaction(transaction);
        Navigator.pop(context);
      }
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final transactionProvider = Provider.of<TransactionProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Transaction'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: <Widget>[
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Amount' ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter the amount';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
               const SizedBox(height: 20),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter the title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 3,
                keyboardType: TextInputType.multiline,
                 validator: (value) {
                  // Allow empty description
                  return null;
                },
              ),
              const SizedBox(height: 20),
              Row(
                children: <Widget>[
                  Text('Date: ${_selectedDate.toLocal()}'.split(' ')[0]),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: () => _selectDate(context),
                    child: const Text('Select date'),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              DropdownButtonFormField<cat.Category>(
                value: _selectedCategory,
                decoration: const InputDecoration(labelText: 'Category'),
                items: transactionProvider.categories
                    .map((category) => DropdownMenuItem<cat.Category>(
                          value: category,
                          child: Text(category.name),
                        ))
                    .toList(),
                onChanged: (category) {
                  setState(() {
                    _selectedCategory = category;
                  });
                },
                 validator: (value) => value == null ? 'field required' : null,
              ),
              const SizedBox(height: 20),
              Row(
                children: <Widget>[
                  Radio<trans.TransactionType>(
                    value: trans.TransactionType.income,
                    groupValue: _selectedType,
                    onChanged: (value) {
                      if (value != null) { // Add null check for safety
                         setState(() {
                          _selectedType = value;
                        });
                      }
                    },
                  ),
                  const Text('Income'),
                  Radio<trans.TransactionType>(
                      value: trans.TransactionType.expense,
                      groupValue: _selectedType,
                    onChanged: (value) {
                       if (value != null) { // Add null check for safety
                        setState(() {
                          _selectedType = value;
                        });
                       }
                    },
                  ),
                  const Text('Expense'),
                ],
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => _saveTransaction(context),
                child: const Text('Save Transaction'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}