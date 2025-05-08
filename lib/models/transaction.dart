class Transaction {
  final String id;
  final String title;
  final double amount;
  final String description;
  final DateTime date;
  final String category;  // Will be 'Income' for income transactions
  final TransactionType type;
  
  Transaction({
    required this.id,
    required this.amount,
    required this.title,
    required this.description,
    required this.date,
    required this.category,
    required this.type,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'amount': amount,
      'date': date.toIso8601String(),
      'category': category,
      'type': type.name,
    };
  }

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'],
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      amount: json['amount'],
      date: DateTime.parse(json['date']),
      category: json['category'],
      type: TransactionType.values.byName(json['type']),
    );
  }
}

enum TransactionType {
  income,
  expense,
}