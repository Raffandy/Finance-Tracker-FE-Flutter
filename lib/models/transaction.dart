class Transaction {
  final int id;
  final String title;
  final String type;
  final double amount;
  final String transactionDate;

  Transaction({
    required this.id,
    required this.title,
    required this.type,
    required this.amount,
    required this.transactionDate,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'],
      title: json['title'],
      type: json['type'],
      amount: json['amount'],
      transactionDate: json['transaction_date'],
    );
  }
}
