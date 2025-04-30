import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/transaction_provider.dart';
import '../models/transaction.dart';

class TotalExpenseScreen extends StatefulWidget {
  static const routeName = '/total-expense';
  final DateTime selectedDate;

   TotalExpenseScreen({
    super.key,
    DateTime? date,
  }) : selectedDate = date ?? DateTime.now();

  @override
  _TotalExpenseScreenState createState() => _TotalExpenseScreenState();
}

class _TotalExpenseScreenState extends State<TotalExpenseScreen> {
  late DateTime _selectedDate;
  int _selectedDay = DateTime.now().day;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.selectedDate;
    _selectedDay = _selectedDate.day;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Total Expense',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildCalendar(context),
          _buildExpenseSummary(context),
          _buildExpenseBreakdown(context),
        ],
      ),
    );
  }

  Widget _buildCalendar(BuildContext context) {
    final currentMonth = DateFormat('MMMM yyyy').format(_selectedDate);
    final daysInMonth = DateTime(_selectedDate.year, _selectedDate.month + 1, 0).day;
    
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: () {
                  setState(() {
                    _selectedDate = DateTime(
                      _selectedDate.year,
                      _selectedDate.month - 1,
                      1,
                    );
                    _selectedDay = 1;
                  });
                },
              ),
              Text(
                currentMonth,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: () {
                  setState(() {
                    _selectedDate = DateTime(
                      _selectedDate.year,
                      _selectedDate.month + 1,
                      1,
                    );
                    _selectedDay = 1;
                  });
                },
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: const [
              Text('M', style: TextStyle(fontSize: 12, color: Color(0xFF91919F))),
              Text('T', style: TextStyle(fontSize: 12, color: Color(0xFF91919F))),
              Text('W', style: TextStyle(fontSize: 12, color: Color(0xFF91919F))),
              Text('T', style: TextStyle(fontSize: 12, color: Color(0xFF91919F))),
              Text('F', style: TextStyle(fontSize: 12, color: Color(0xFF91919F))),
              Text('S', style: TextStyle(fontSize: 12, color: Color(0xFF91919F))),
              Text('S', style: TextStyle(fontSize: 12, color: Color(0xFF91919F))),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: daysInMonth,
            itemBuilder: (context, index) {
              final day = index + 1;
              final isSelected = day == _selectedDay;
              
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedDay = day;
                    _selectedDate = DateTime(
                      _selectedDate.year,
                      _selectedDate.month,
                      day,
                    );
                  });
                },
                child: Container(
                  width: 40,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: isSelected ? Theme.of(context).colorScheme.secondary : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    day.toString(),
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.black,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildExpenseSummary(BuildContext context) {
    final transactionProvider = Provider.of<TransactionProvider>(context);
    final monthlyTransactions = transactionProvider.getTransactionsByMonth(_selectedDate);
    final expenseTransactions = monthlyTransactions.where((tx) => tx.type == TransactionType.expense).toList();
    
    final totalExpense = expenseTransactions.fold(
      0.0, 
      (sum, transaction) => sum + transaction.amount
    );
    
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'You Spent',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
              Text(
                ' \$${totalExpense.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFFD3C4A),
                ),
              ),
              Text(
                ' this month',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildPercentageIndicator(
                  percentage: 75.78,
                  color: Theme.of(context).colorScheme.primary,
                  label: '',
                ),
              ),
              Expanded(
                child: _buildPercentageIndicator(
                  percentage: 24.22,
                  color: Colors.grey[300]!,
                  label: '',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPercentageIndicator({
    required double percentage,
    required Color color,
    required String label,
  }) {
    return Container(
      height: 16,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildExpenseBreakdown(BuildContext context) {
    final transactionProvider = Provider.of<TransactionProvider>(context);
    final monthlyTransactions = transactionProvider.getTransactionsByMonth(_selectedDate);
    final expenseTransactions = monthlyTransactions.where((tx) => tx.type == TransactionType.expense).toList();
    
    // Group transactions by category
    Map<String, double> categoryTotals = {};
    for (var transaction in expenseTransactions) {
      categoryTotals.update(
        transaction.category,
        (value) => value + transaction.amount,
        ifAbsent: () => transaction.amount,
      );
    }
    
    final totalExpense = expenseTransactions.fold(
      0.0, 
      (sum, transaction) => sum + transaction.amount
    );
    
    // Calculate percentages for pie chart
    Map<String, double> categoryPercentages = {};
    categoryTotals.forEach((category, amount) {
      categoryPercentages[category] = (amount / totalExpense) * 100;
    });
    
    // Default categories if none exist in data
    if (categoryPercentages.isEmpty) {
      categoryPercentages = {
        'Food And Drinks': 35.0,
        'Shopping': 45.0,
        'Healthcare': 20.0,
      };
    }
    
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Analytics',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'View All',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            Expanded(
              child: Row(
                children: [
                  // Pie Chart
                  Expanded(
                    flex: 3,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 0,
                        centerSpaceRadius: 70,
                        sections: _buildPieChartSections(categoryPercentages),
                      ),
                    ),
                  ),
                  
                  // Legend
                  Expanded(
                    flex: 2,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 16.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLegendItem(
                            context, 
                            'Food And Drinks', 
                            '\$${(totalExpense * 0.35).toStringAsFixed(0)}',
                            const Color(0xFF6C60FE), // Purple
                            35,
                          ),
                          const SizedBox(height: 16),
                          _buildLegendItem(
                            context, 
                            'Shopping', 
                            '\$${(totalExpense * 0.45).toStringAsFixed(0)}',
                            const Color(0xFFF39534), // Orange
                            45,
                          ),
                          const SizedBox(height: 16),
                          _buildLegendItem(
                            context, 
                            'Healthcare', 
                            '\$${(totalExpense * 0.20).toStringAsFixed(0)}',
                            const Color(0xFF3A8FFF), // Blue
                            20,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<PieChartSectionData> _buildPieChartSections(Map<String, double> categoryPercentages) {
    final colors = [
      const Color(0xFF6C60FE), // Purple for Food And Drinks
      const Color(0xFFF39534), // Orange for Shopping
      const Color(0xFF3A8FFF), // Blue for Healthcare
      const Color(0xFF7ED321), // Green for other categories
      const Color(0xFFFD3C4A), // Red for other categories
    ];
    
    int colorIndex = 0;
    List<PieChartSectionData> sections = [];
    
    categoryPercentages.forEach((category, percentage) {
      final color = colors[colorIndex % colors.length];
      colorIndex++;
      
      sections.add(
        PieChartSectionData(
          color: color,
          value: percentage,
          title: '', // No title inside pie chart
          radius: 80,
          titleStyle: const TextStyle(
            fontSize: 0,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      );
    });
    
    return sections;
  }

  Widget _buildLegendItem(
    BuildContext context,
    String title,
    String amount,
    Color color,
    int percentage,
  ) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
              Text(
                amount,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            '$percentage%',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}