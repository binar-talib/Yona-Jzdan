import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/transaction_provider.dart';
import '../models/transaction.dart';
import '../models/category.dart' as cat;

class AnalyticsScreen extends StatelessWidget {
  static const routeName = '/analytics';
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Analytics')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Consumer<TransactionProvider>(
          builder:
              (context, transactionProvider, child) =>
                  AnalyticsContent(transactionProvider: transactionProvider),
        ),
      ),
    );
  }
}

class AnalyticsContent extends StatefulWidget {
  final TransactionProvider transactionProvider;

  const AnalyticsContent({super.key, required this.transactionProvider});

  @override
  State<AnalyticsContent> createState() => _AnalyticsContentState();
}

class _AnalyticsContentState extends State<AnalyticsContent> {
  String _selectedType = 'All';
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now();
  cat.Category? _selectedCategory;
  List<String> _titles = [];

  @override
  Widget build(BuildContext context) {
    List<Transaction> transactions;
    if (_selectedType == 'Daily') {
      transactions = widget.transactionProvider.getTransactionsByDay(
        DateTime.now(),
      );
    } else if (_selectedType == 'Monthly') {
      transactions = widget.transactionProvider.getTransactionsByMonth(
        DateTime.now(),
      );
    } else if (_selectedType == 'Yearly') {
      transactions = widget.transactionProvider.getTransactionsByYear(
        DateTime.now(),
      );
    } else if (_selectedType == 'All') {
      transactions = widget.transactionProvider.transactions;
    } else {
      transactions = widget.transactionProvider.getTransactionsByDateRange(
        _startDate,
        _endDate,
      );
    }

    final categories = widget.transactionProvider.categories;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            DropdownButton<String>(
              value: _selectedType,
              onChanged: (String? newValue) {
                if (newValue != null) {
                  // Keep null check for safety
                  setState(() {
                    _selectedType = newValue;
                    _selectedCategory =
                        null; // Reset category when type changes
                    _titles = []; // Reset titles when type changes
                  });
                }
              },
              items:
                  <String>[
                    'Daily',
                    'Monthly',
                    'Yearly',
                    'Date Range',
                    "All",
                  ].map<DropdownMenuItem<String>>((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
            ),
            if (_selectedType == 'All' && categories.isNotEmpty)
              DropdownButton<cat.Category?>(
                value: _selectedCategory,
                hint: const Text('Select Category'),
                onChanged: (cat.Category? newValue) {
                  setState(() {
                    _selectedCategory = newValue;
                    if (newValue != null) {
                      _titles =
                          transactions
                              .where((tx) => tx.category == newValue.name)
                              .map((tx) => tx.title) // Removed redundant !
                              .toList();
                    } else {
                      _titles = [];
                    }
                  });
                },
                items:
                    [
                          const DropdownMenuItem<cat.Category?>(
                            value: null,
                            child: Text('All Categories'),
                          ),
                        ]
                        .followedBy(
                          categories.map<DropdownMenuItem<cat.Category?>>((
                            cat.Category category,
                          ) {
                            return DropdownMenuItem<cat.Category?>(
                              value: category,
                              child: Text(category.name),
                            );
                          }),
                        )
                        .toList(),
              ),
          ],
        ),
        if (_selectedType == 'Date Range')
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              ElevatedButton(
                onPressed: () async {
                  final DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: _startDate,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) {
                    setState(() {
                      _startDate = picked;
                    });
                  }
                },
                child: Text(
                  'Start Date: ${_startDate.toLocal().toString().split(' ')[0]}',
                ),
              ),
              ElevatedButton(
                onPressed: () async {
                  final DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: _endDate,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) {
                    setState(() {
                      _endDate = picked;
                    });
                  }
                },
                child: Text(
                  'End Date: ${_endDate.toLocal().toString().split(' ')[0]}',
                ),
              ),
            ],
          ),
        Expanded(
          child:
              transactions.isNotEmpty
                  ? PieChart(
                    PieChartData(
                      sections: _generatePieSections(transactions),
                      sectionsSpace: 2,
                      centerSpaceRadius: 40,
                    ),
                  )
                  : const Center(child: Text("No transactions in this period")),
        ),
        if (_selectedCategory != null && _titles.isNotEmpty)
          Expanded(
            child: ListView.builder(
              itemCount: _titles.length,
              itemBuilder: (context, index) {
                return ListTile(title: Text(_titles[index]));
              },
            ),
          )
        else if (_selectedCategory != null && _titles.isEmpty)
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Text('No titles for this category in the selected period.'),
          ),
      ],
    );
  }

  List<PieChartSectionData> _generatePieSections(
    List<Transaction> transactions,
  ) {
    Map<String, double> categoryTotals = {};

    // Calculate totals only for expense transactions for the pie chart
    final expenseTransactions = transactions.where(
      (tx) => tx.type == TransactionType.expense,
    );

    for (var transaction in expenseTransactions) {
      categoryTotals.update(
        transaction.category,
        (value) => value + transaction.amount,
        ifAbsent: () => transaction.amount,
      );
    }

    // Create a separate section for income if needed
    final incomeTransactions = transactions.where(
      (tx) => tx.type == TransactionType.income,
    );
    double totalIncome = 0;
    for (var transaction in incomeTransactions) {
      totalIncome += transaction.amount;
    }

    // Add income as a separate category if there are income transactions
    if (totalIncome > 0) {
      categoryTotals['Income'] = totalIncome;
    }

    // Define a list of colors (add more if you have many categories)
    final List<Color> colors = [
      Colors.blue,
      Colors.red,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.yellow,
      Colors.cyan,
      Colors.pink,
    ];
    int colorIndex = 0;

    // Filter out zero totals before mapping
    final positiveTotals = categoryTotals.entries.where(
      (entry) => entry.value > 0,
    );

    return positiveTotals.map((entry) {
      final color = colors[colorIndex % colors.length];
      colorIndex++;
      return PieChartSectionData(
        color: color,
        value: entry.value,
        title: '${entry.key} ${entry.value.toStringAsFixed(2)}',
        radius: 80, // Adjust radius as needed
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          shadows: [
            // Add shadow for better readability
            Shadow(
              offset: Offset(1.0, 1.0),
              blurRadius: 2.0,
              color: Color.fromARGB(150, 0, 0, 0),
            ),
          ],
        ),
        titlePositionPercentageOffset:
            0.6, // Adjust position of text inside slice
      );
    }).toList();
  }
}
