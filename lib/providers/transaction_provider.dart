import 'package:flutter/foundation.dart';
import '../models/category.dart' as cat; // Corrected path
import '../models/transaction.dart'; // Corrected path

class TransactionProvider extends ChangeNotifier {
  final List<Transaction> _transactions = [];
  final List<cat.Category> _categories = [];

  List<Transaction> get transactions => List.unmodifiable(_transactions);
  List<cat.Category> get categories => List.unmodifiable(_categories);

  /// Adds a new transaction and notifies listeners.
  void addTransaction(Transaction transaction) {
    _transactions.add(transaction);
    notifyListeners();
  }

  /// Deletes a transaction by [id] and notifies listeners.
  void deleteTransaction(String id) {
    _transactions.removeWhere((tx) => tx.id == id);
    notifyListeners();
  }

  /// Edits an existing transaction. If not found, does nothing.
  void editTransaction(Transaction updatedTransaction) {
    final index = _transactions.indexWhere((tx) => tx.id == updatedTransaction.id);
    if (index != -1) {
      _transactions[index] = updatedTransaction;
      notifyListeners();
    }
  }

  /// Adds a new category and notifies listeners.
  void addCategory(cat.Category category) {
    _categories.add(category);
    notifyListeners();
  }

  /// Deletes a category by [id] and notifies listeners.
  void deleteCategory(String id) {
    _categories.removeWhere((cat) => cat.id == id);
    notifyListeners();
  }

  /// Returns transactions between [startDate] and [endDate], inclusive.
  List<Transaction> getTransactionsByDateRange(DateTime startDate, DateTime endDate) {
    return _transactions
        .where((tx) =>
            tx.date.isAfter(startDate.subtract(const Duration(days: 1))) && // Adjust for inclusivity
            tx.date.isBefore(endDate.add(const Duration(days: 1))))        // Adjust for inclusivity
        .toList();
  }

    double getCurrentMonthBalance() {
    final now = DateTime.now();
    final currentMonthTransactions = _transactions.where((transaction) =>
        transaction.date.year == now.year &&
        transaction.date.month == now.month);
    double balance = 0;
    for (var transaction in currentMonthTransactions) {
      if (transaction.type == TransactionType.income) {
        balance += transaction.amount;
      } else {
        balance -= transaction.amount;
      }
    }
    return balance;
    } // Closing bracket for getCurrentMonthBalance

  /// Returns transactions for a specific [date].
  List<Transaction> getTransactionsByDay(DateTime date) {
    return _transactions
        .where((tx) =>
            tx.date.year == date.year &&
            tx.date.month == date.month &&
            tx.date.day == date.day)
        .toList();
  }

  /// Returns transactions for a specific [month] and [year].
  List<Transaction> getTransactionsByMonth(DateTime date) {
    return _transactions
        .where((tx) =>
            tx.date.year == date.year &&
            tx.date.month == date.month)
        .toList();
  }

    /// Returns transactions for a specific [year].
  List<Transaction> getTransactionsByYear(DateTime date) {
    return _transactions
        .where((transaction) => transaction.date.year == date.year)
        .toList();
  }
}
