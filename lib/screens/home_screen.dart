import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transaction.dart';
import '../providers/transaction_provider.dart';
import 'create_transaction_screen.dart';
import 'manage_categories_screen.dart';
import 'analytics_screen.dart';

class HomeScreen extends StatefulWidget {
  static const routeName = '/home';
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildBody(context),
      floatingActionButton: FloatingActionButton(
        // Updated icon
        onPressed: () {
          Navigator.of(context).pushNamed(CreateTransactionScreen.routeName);
        },
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics),
            label: 'Expenses',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.category),
            label: 'Categories',
          ),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  Widget _buildBody(BuildContext context) {
    if (_selectedIndex == 0) {
      return _buildHomeContent(context);
    } else if (_selectedIndex == 1) {
      //index 1 is expense
      return const AnalyticsScreen();
    } else if (_selectedIndex == 2) {
      //index 2 is categories
      return const ManageCategoriesScreen();
    } else {
      // Added as a fallback
      return const Center(child: Text('No Page Selected'));
    }
  }

  Widget _buildHomeContent(BuildContext context) {
    return Consumer<TransactionProvider>(
      builder: (context, transactionProvider, child) {
        List<Transaction> transactions = transactionProvider.transactions;
        return Column(
          children: <Widget>[
            // Total Balance Card
            Card(
              margin: const EdgeInsets.all(16.0),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15.0),
              ),
              color:
                  Theme.of(
                    context,
                  ).primaryColor, // Use the primary color for the card
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Text(
                      'Total Balance',
                      style: TextStyle(fontSize: 18, color: Colors.white),
                    ),
                    Text(
                      transactionProvider
                          .getCurrentMonthBalance()
                          .toStringAsFixed(2),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: SizedBox(
                height: 200, // Placeholder height
                child: Center(child: Text('Analytics Bar Chart Placeholder')),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: transactions.length,
                itemBuilder: (ctx, index) {
                  final transaction = transactions[index];
                  return Card(
                    child: ListTile(
                      title: Text(transaction.title),
                      subtitle: Text(
                        // Removed $ here
                        '${transaction.description} - ${transaction.amount.toStringAsFixed(2)}',
                      ),
                      trailing: Icon(
                        transaction.type == TransactionType.income
                            ? Icons.arrow_upward
                            : Icons.arrow_downward,
                        color:
                            transaction.type == TransactionType.income
                                ? Colors.green
                                : Colors.red,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
