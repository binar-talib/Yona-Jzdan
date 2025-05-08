import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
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
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Theme.of(context).colorScheme.primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _saveTransaction(BuildContext context) {
    if (_formKey.currentState?.validate() ?? false) {
      final transactionProvider =
          Provider.of<TransactionProvider>(context, listen: false);

      // For income transactions, we don't require a category
      if (_selectedType == trans.TransactionType.income || _selectedCategory != null) {
        final transaction = trans.Transaction(
          id: const Uuid().v4(),
          title: _titleController.text,
          amount: double.parse(_amountController.text),
          date: _selectedDate,
          // Use a default category name for income or the selected category for expenses
          category: _selectedType == trans.TransactionType.income ? 'Income' : _selectedCategory!.name,
          type: _selectedType,
          description: _descriptionController.text,
        );
        transactionProvider.addTransaction(transaction);
        Navigator.pop(context);
      } else {
        // Show an error message if no category is selected for expenses
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a category for expenses')),
        );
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
        title: const Text(
          'Add Transaction',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _buildTransactionTypeSelector(),
                const SizedBox(height: 24),
                _buildAmountInput(),
                const SizedBox(height: 24),
                _buildDetailsCard(transactionProvider),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTransactionTypeSelector() {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () {
              setState(() {
                _selectedType = trans.TransactionType.income;
                // Reset the selected category when switching to income
                _selectedCategory = null;
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: _selectedType == trans.TransactionType.income
                    ? const Color(0xFF00A86B).withOpacity(0.2)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _selectedType == trans.TransactionType.income
                      ? const Color(0xFF00A86B)
                      : Colors.grey.shade300,
                  width: 1,
                ),
              ),
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.arrow_downward,
                    color: _selectedType == trans.TransactionType.income
                        ? const Color(0xFF00A86B)
                        : Colors.grey,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Income',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _selectedType == trans.TransactionType.income
                          ? const Color(0xFF00A86B)
                          : Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: GestureDetector(
            onTap: () {
              setState(() {
                _selectedType = trans.TransactionType.expense;
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: _selectedType == trans.TransactionType.expense
                    ? const Color(0xFFFD3C4A).withOpacity(0.2)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _selectedType == trans.TransactionType.expense
                      ? const Color(0xFFFD3C4A)
                      : Colors.grey.shade300,
                  width: 1,
                ),
              ),
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.arrow_upward,
                    color: _selectedType == trans.TransactionType.expense
                        ? const Color(0xFFFD3C4A)
                        : Colors.grey,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Expense',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _selectedType == trans.TransactionType.expense
                          ? const Color(0xFFFD3C4A)
                          : Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAmountInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'How much?',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _amountController,
          keyboardType: TextInputType.number,
          style: TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.bold,
            color: _selectedType == trans.TransactionType.income
                ? const Color(0xFF00A86B)
                : const Color(0xFFFD3C4A),
          ),
          decoration: InputDecoration(
            prefixIcon: Icon(
              Icons.attach_money,
              size: 40,
              color: _selectedType == trans.TransactionType.income
                  ? const Color(0xFF00A86B)
                  : const Color(0xFFFD3C4A),
            ),
            hintText: '0',
            hintStyle: TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.bold,
              color: _selectedType == trans.TransactionType.income
                  ? const Color(0xFF00A86B).withOpacity(0.5)
                  : const Color(0xFFFD3C4A).withOpacity(0.5),
            ),
            border: InputBorder.none,
            contentPadding: EdgeInsets.zero,
          ),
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
      ],
    );
  }

  Widget _buildDetailsCard(TransactionProvider provider) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      elevation: 0,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTextField(
              controller: _titleController,
              icon: Icons.title,
              label: 'Title',
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter the title';
                }
                return null;
              },
            ),
            const Divider(),
            _buildTextField(
              controller: _descriptionController,
              icon: Icons.description,
              label: 'Description (Optional)',
              validator: (value) {
                return null;
              },
            ),
            const Divider(),
            _buildDateField(),
            
            // Only show category selection for expenses
            if (_selectedType == trans.TransactionType.expense) ...[
              const Divider(),
              _buildCategoryDropdown(provider),
            ],
            
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => _saveTransaction(context),
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: _selectedType == trans.TransactionType.income
                    ? const Color(0xFF00A86B)
                    : const Color(0xFFFD3C4A),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text(
                'Continue',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required IconData icon,
    required String label,
    required String? Function(String?) validator,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              icon,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: TextFormField(
              controller: controller,
              decoration: InputDecoration(
                hintText: label,
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
              validator: validator,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateField() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: GestureDetector(
        onTap: () => _selectDate(context),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.calendar_today,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                DateFormat('MMMM dd, yyyy').format(_selectedDate),
                style: const TextStyle(
                  fontSize: 16,
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Colors.grey[400],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryDropdown(TransactionProvider provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.category,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: DropdownButtonFormField<cat.Category>(
              value: _selectedCategory,
              decoration: const InputDecoration(
                hintText: 'Category',
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
              icon: Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Colors.grey[400],
              ),
              items: provider.categories
                  .map((category) => DropdownMenuItem<cat.Category>(
                        value: category,
                        child: Text(
                          category.name,
                          style: const TextStyle(
                            fontSize: 16,
                          ),
                        ),
                      ))
                  .toList(),
              onChanged: (category) {
                setState(() {
                  _selectedCategory = category;
                });
              },
              validator: (value) => value == null ? 'Please select a category' : null,
            ),
          ),
        ],
      ),
    );
  }
}