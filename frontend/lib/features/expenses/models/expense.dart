class Expense {
  final int id;
  final int tripId;
  final String description;
  final double amount;
  final String currency;
  final int payerId;
  final String payerName;
  final List<ExpenseSplit> splits;
  final DateTime createdAt;
  final int splitCount;

  Expense({
    required this.id,
    required this.tripId,
    required this.description,
    required this.amount,
    required this.currency,
    required this.payerId,
    required this.payerName,
    required this.splits,
    required this.createdAt,
    this.splitCount = 1,
  });

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'],
      tripId: json['trip'] ?? 0,
      description: json['title'] ?? json['description'],
      amount: double.tryParse(json['amount'].toString()) ?? 0.0,
      currency: json['currency'] ?? 'USD',
      payerId: json['payer'] is int
          ? json['payer']
          : (json['payer'] != null ? json['payer']['id'] ?? 0 : 0),
      payerName: json['payer'] is Map
          ? (json['payer']['username'] ?? 'Unknown')
          : (json['payer_name'] ?? 'Unknown'),
      splits: (json['splits'] as List?)
              ?.map((s) => ExpenseSplit.fromJson(s))
              .toList() ??
          [],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      splitCount: json['split_count'] ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'trip': tripId,
      'title': description,
      'amount': amount.toString(),
      'currency': currency,
      'splits': splits.map((s) => s.toJson()).toList(),
      'split_count': splitCount,
    };
  }
}

class ExpenseSplit {
  final int? id;
  final int userId;
  final String userName;
  final double amount;

  ExpenseSplit({
    this.id,
    required this.userId,
    required this.userName,
    required this.amount,
  });

  factory ExpenseSplit.fromJson(Map<String, dynamic> json) {
    return ExpenseSplit(
      id: json['id'],
      userId: json['user'],
      userName: json['user_name'] ?? 'Unknown',
      amount: double.parse(json['amount'].toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user': userId,
      'amount': amount.toString(),
    };
  }
}
