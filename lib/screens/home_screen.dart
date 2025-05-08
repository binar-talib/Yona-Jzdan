import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/transaction.dart';
import '../providers/transaction_provider.dart';
import 'create_transaction_screen.dart';
import 'expenses_screen.dart';
import 'analytics_screen.dart'; // Added import for AnalyticsScreen
import 'manage_categories_screen.dart';

class HomeScreen extends StatefulWidget {
  static const routeName = '/home';
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  String _currentYear = DateFormat('yyyy').format(DateTime.now());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Home',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: _buildBody(context),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Theme.of(context).colorScheme.primary,
        onPressed: () {
          Navigator.of(context).pushNamed(CreateTransactionScreen.routeName);
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        notchMargin: 6.0,
        shape: const CircularNotchedRectangle(),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            IconButton(
              icon: Icon(
                Icons.home,
                color:
                    _selectedIndex == 0
                        ? Theme.of(context).colorScheme.primary
                        : const Color(0xFF91919F),
                size: _selectedIndex == 0 ? 28 : 24,
              ),
              onPressed: () => _onItemTapped(0),
            ),
            IconButton(
              icon: Icon(
                Icons.insert_chart_outlined,
                color:
                    _selectedIndex == 1
                        ? Theme.of(context).colorScheme.primary
                        : const Color(0xFF91919F),
                size: _selectedIndex == 1 ? 28 : 24,
              ),
              onPressed: () => _onItemTapped(1),
            ),
            const SizedBox(width: 40), // Space for FAB
            IconButton(
              icon: Icon(
                Icons.account_balance_wallet_outlined,
                color:
                    _selectedIndex == 2
                        ? Theme.of(context).colorScheme.primary
                        : const Color(0xFF91919F),
                size: _selectedIndex == 2 ? 28 : 24,
              ),
              onPressed: () => _onItemTapped(2),
            ),
            IconButton(
              icon: Icon(
                Icons.person_outline,
                color:
                    _selectedIndex == 3
                        ? Theme.of(context).colorScheme.primary
                        : const Color(0xFF91919F),
                size: _selectedIndex == 3 ? 28 : 24,
              ),
              onPressed: () => _onItemTapped(3),
            ),
          ],
        ),
      ),
    );
  }

  void _onItemTapped(int index) {
    // Just update the state to show the appropriate tab content
    setState(() => _selectedIndex = index);
  }

  Widget _buildBody(BuildContext context) {
    if (_selectedIndex == 0) {
      return _buildHomeContent(context);
    } else if (_selectedIndex == 1) {
      return const ExpensesScreen(); // Displays within the current screen
    } else if (_selectedIndex == 2) {
      return const ManageCategoriesScreen(); // Displays within the current screen
    } else {
      return const Center(child: Text('Profile Page'));
    }
  }

  Widget _buildHomeContent(BuildContext context) {
    return Consumer<TransactionProvider>(
      builder: (context, transactionProvider, child) {
        List<Transaction> transactions = transactionProvider.transactions;
        return SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _buildBalanceCard(context, transactionProvider),
              _buildAnalytics(context, transactionProvider),
              _buildTransactionsList(context, transactions),
            ],
          ),
        );
      },
    );
  }

  // Rest of your code remains the same...
  // _buildBalanceCard, _buildAnalytics, _buildTransactionsList methods
  Widget _buildBalanceCard(BuildContext context, TransactionProvider provider) {
    return Padding(
      padding: const EdgeInsets.all(16.0),

      child: Card(
        color: const Color(0xFF1F2037), // Dark blue/purple color
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(width: double.infinity),
              const Text(
                'Total Balance',
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
              const SizedBox(height: 8),
              Text(
                '\$${provider.getCurrentMonthBalance().toStringAsFixed(2)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnalytics(BuildContext context, TransactionProvider provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Analytics',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              DropdownButton<String>(
                value: _currentYear,
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    setState(() {
                      _currentYear = newValue;
                    });
                  }
                },
                items:
                    <String>[
                      '2022',
                      '2023',
                      '2024',
                      '2025',
                    ].map<DropdownMenuItem<String>>((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                underline: Container(height: 0),
                icon: Icon(
                  Icons.keyboard_arrow_down,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 180,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: 3000,
                barTouchData: BarTouchData(enabled: false),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (double value, TitleMeta meta) {
                        const titles = [
                          'Jan',
                          'Feb',
                          'Mar',
                          'Apr',
                          'May',
                          'Jun',
                          'Jul',
                        ];
                        final int index = value.toInt();
                        if (index >= 0 && index < titles.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              titles[index],
                              style: const TextStyle(
                                color: Color(0xFF91919F),
                                fontSize: 12,
                              ),
                            ),
                          );
                        }
                        return const Text('');
                      },
                      reservedSize: 30,
                    ),
                  ),
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barGroups: [
                  BarChartGroupData(
                    x: 0,
                    barRods: [
                      BarChartRodData(
                        toY: 1400,
                        color: const Color(0xFFEEE5FF),
                        width: 28,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(6),
                          topRight: Radius.circular(6),
                        ),
                      ),
                    ],
                  ),
                  BarChartGroupData(
                    x: 1,
                    barRods: [
                      BarChartRodData(
                        toY: 1800,
                        color: const Color(0xFFEEE5FF),
                        width: 28,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(6),
                          topRight: Radius.circular(6),
                        ),
                      ),
                    ],
                  ),
                  BarChartGroupData(
                    x: 2,
                    barRods: [
                      BarChartRodData(
                        toY: 2200,
                        color: const Color(0xFFEEE5FF),
                        width: 28,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(6),
                          topRight: Radius.circular(6),
                        ),
                      ),
                    ],
                  ),
                  BarChartGroupData(
                    x: 3,
                    barRods: [
                      BarChartRodData(
                        toY: 2100,
                        color: Theme.of(context).colorScheme.primary,
                        width: 28,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(6),
                          topRight: Radius.circular(6),
                        ),
                      ),
                    ],
                  ),
                  BarChartGroupData(
                    x: 4,
                    barRods: [
                      BarChartRodData(
                        toY: 2500,
                        color: const Color(0xFFEEE5FF),
                        width: 28,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(6),
                          topRight: Radius.circular(6),
                        ),
                      ),
                    ],
                  ),
                  BarChartGroupData(
                    x: 5,
                    barRods: [
                      BarChartRodData(
                        toY: 1800,
                        color: const Color(0xFFEEE5FF),
                        width: 28,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(6),
                          topRight: Radius.circular(6),
                        ),
                      ),
                    ],
                  ),
                  BarChartGroupData(
                    x: 6,
                    barRods: [
                      BarChartRodData(
                        toY: 2100,
                        color: const Color(0xFFEEE5FF),
                        width: 28,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(6),
                          topRight: Radius.circular(6),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionsList(
    BuildContext context,
    List<Transaction> transactions,
  ) {
    if (transactions.isEmpty) {
      return const Expanded(
        child: Center(child: Text('No transactions yet. Add some!')),
      );
    }

    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Transactions',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: () {
                    // Navigate to transaction history
                    Navigator.of(context).pushNamed(AnalyticsScreen.routeName);
                  },
                  child: Text(
                    'View All',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              itemCount:
                  transactions.length > 5
                      ? 5
                      : transactions.length, // Show max 5 transactions
              itemBuilder: (ctx, index) {
                final transaction = transactions[index];

                // Create brand icon based on transaction title or type
                Widget brandIcon;
                if (transaction.title.toLowerCase().contains('puma')) {
                  brandIcon = Image.network(
                    'https://upload.wikimedia.org/wikipedia/commons/8/88/Puma_logo.png',
                    width: 40,
                    height: 40,
                  );
                } else if (transaction.title.toLowerCase().contains('nike')) {
                  brandIcon = Image.network(
                    'https://upload.wikimedia.org/wikipedia/commons/a/a6/Logo_NIKE.svg',
                    width: 40,
                    height: 40,
                  );
                } else {
                  brandIcon = Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color:
                          transaction.type == TransactionType.expense
                              ? Colors.red.withOpacity(0.1)
                              : Colors.green.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      transaction.type == TransactionType.expense
                          ? Icons.shopping_bag
                          : Icons.attach_money,
                      color:
                          transaction.type == TransactionType.expense
                              ? Colors.red
                              : Colors.green,
                    ),
                  );
                }

                // For income transactions, show a different subtitle
                final subtitle =
                    transaction.type == TransactionType.income
                        ? "Income"
                        : transaction.category;

                return Card(
                  elevation: 0,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      children: [
                        brandIcon,
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                transaction.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                subtitle,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              transaction.type == TransactionType.expense
                                  ? '-\$${transaction.amount.toStringAsFixed(2)}'
                                  : '+\$${transaction.amount.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color:
                                    transaction.type == TransactionType.expense
                                        ? Colors.red
                                        : Colors.green,
                              ),
                            ),
                            Text(
                              DateFormat(
                                'E, dd MMMM yyyy',
                              ).format(transaction.date),
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
