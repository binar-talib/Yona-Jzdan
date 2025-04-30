import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/category.dart' as cat;
import '../providers/transaction_provider.dart';

class ManageCategoriesScreen extends StatefulWidget {
  static const routeName = '/manage_categories';
  const ManageCategoriesScreen({super.key});

  @override
  _ManageCategoriesScreenState createState() => _ManageCategoriesScreenState();
}

class _ManageCategoriesScreenState extends State<ManageCategoriesScreen> {
  final _formKey = GlobalKey<FormState>();
  final _categoryNameController = TextEditingController();
  bool _isAddingCategory = false;

  void _addCategory(BuildContext context) {
    if (_formKey.currentState!.validate()) {
      final transactionProvider =
          Provider.of<TransactionProvider>(context, listen: false);
      final category = cat.Category(
        id: const Uuid().v4(),
        name: _categoryNameController.text,
      );
      transactionProvider.addCategory(category);
      _categoryNameController.clear();
      setState(() {
        _isAddingCategory = false;
      });
      FocusScope.of(context).unfocus();
    }
  }

  void _deleteCategory(BuildContext context, String categoryId) {
    final transactionProvider =
        Provider.of<TransactionProvider>(context, listen: false);
    transactionProvider.deleteCategory(categoryId);
  }

  @override
  void dispose() {
    _categoryNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final transactionProvider = Provider.of<TransactionProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Categories',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: _isAddingCategory
                    ? _buildCategoryForm()
                    : _buildAddCategoryButton(),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: _buildCategoriesList(transactionProvider),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddCategoryButton() {
    return InkWell(
      onTap: () {
        setState(() {
          _isAddingCategory = true;
        });
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.add,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(width: 16),
            const Text(
              'Add New Category',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryForm() {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          TextFormField(
            controller: _categoryNameController,
            decoration: InputDecoration(
              hintText: 'Category Name',
              filled: true,
              fillColor: Colors.grey[100],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter a category name';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _isAddingCategory = false;
                    });
                    _categoryNameController.clear();
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.grey[700],
                    side: BorderSide(color: Colors.grey[300]!),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _addCategory(context),
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text('Add'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriesList(TransactionProvider provider) {
    if (provider.categories.isEmpty) {
      return const Center(
        child: Text('No categories yet. Add some!'),
      );
    }

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      elevation: 0,
      color: Colors.white,
      child: ListView.separated(
        padding: EdgeInsets.zero,
        itemCount: provider.categories.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final category = provider.categories[index];
          return ListTile(
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _getCategoryColor(index).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                _getCategoryIcon(category.name),
                color: _getCategoryColor(index),
                size: 20,
              ),
            ),
            title: Text(
              category.name,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
              ),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () => _deleteCategory(context, category.id),
            ),
          );
        },
      ),
    );
  }

  Color _getCategoryColor(int index) {
    final colors = [
      const Color(0xFFFD3C4A), // Red
      const Color(0xFF7F3DFF), // Purple
      const Color(0xFFF39534), // Orange
      const Color(0xFF00A86B), // Green
      const Color(0xFF0077FF), // Blue
    ];
    return colors[index % colors.length];
  }

  IconData _getCategoryIcon(String categoryName) {
    final name = categoryName.toLowerCase();
    if (name.contains('food') || name.contains('grocery') || name.contains('restaurant')) {
      return Icons.restaurant;
    } else if (name.contains('shopping') || name.contains('cloth')) {
      return Icons.shopping_bag;
    } else if (name.contains('health') || name.contains('medical')) {
      return Icons.medical_services;
    } else if (name.contains('transport') || name.contains('travel')) {
      return Icons.directions_car;
    } else if (name.contains('entertainment') || name.contains('movie')) {
      return Icons.movie;
    } else if (name.contains('bill') || name.contains('utility')) {
      return Icons.receipt;
    } else if (name.contains('salary') || name.contains('income')) {
      return Icons.account_balance_wallet;
    } else {
      return Icons.category;
    }
  }
}