class Expense {
  final String id;
  final String tripId;
  final String title;
  final double amount;
  final String currency;
  final String category;
  final DateTime date;
  final ExpenseUser paidBy;
  final List<ExpenseParticipant> participants;

  const Expense({
    required this.id,
    required this.tripId,
    required this.title,
    required this.amount,
    required this.currency,
    required this.category,
    required this.date,
    required this.paidBy,
    required this.participants,
  });

  factory Expense.fromJson(Map<String, dynamic> json) => Expense(
        id: json['id'] as String,
        tripId: json['tripId'] as String,
        title: json['title'] as String,
        amount: (json['amount'] as num).toDouble(),
        currency: json['currency'] as String? ?? 'USD',
        category: json['category'] as String? ?? 'OTHER',
        date: DateTime.parse(json['date'] as String),
        paidBy: ExpenseUser.fromJson(json['paidBy'] as Map<String, dynamic>),
        participants: (json['participants'] as List<dynamic>? ?? [])
            .map((e) => ExpenseParticipant.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class ExpenseParticipant {
  final String id;
  final String userId;
  final double share;
  final bool settled;
  final ExpenseUser user;

  const ExpenseParticipant({
    required this.id,
    required this.userId,
    required this.share,
    required this.settled,
    required this.user,
  });

  factory ExpenseParticipant.fromJson(Map<String, dynamic> json) =>
      ExpenseParticipant(
        id: json['id'] as String,
        userId: json['userId'] as String,
        share: (json['share'] as num).toDouble(),
        settled: json['settled'] as bool? ?? false,
        user: ExpenseUser.fromJson(json['user'] as Map<String, dynamic>),
      );
}

class ExpenseUser {
  final String id;
  final String name;
  final String? avatarUrl;

  const ExpenseUser({required this.id, required this.name, this.avatarUrl});

  factory ExpenseUser.fromJson(Map<String, dynamic> json) => ExpenseUser(
        id: json['id'] as String,
        name: json['name'] as String,
        avatarUrl: json['avatarUrl'] as String?,
      );
}

class ExpenseSummary {
  final double totalSpent;
  final Map<String, double> balances;
  final List<DebtTransaction> transactions;

  const ExpenseSummary({
    required this.totalSpent,
    required this.balances,
    required this.transactions,
  });

  factory ExpenseSummary.fromJson(Map<String, dynamic> json) => ExpenseSummary(
        totalSpent: (json['totalSpent'] as num).toDouble(),
        balances: Map<String, double>.from(
          (json['balances'] as Map<String, dynamic>)
              .map((k, v) => MapEntry(k, (v as num).toDouble())),
        ),
        transactions: (json['transactions'] as List<dynamic>? ?? [])
            .map((e) => DebtTransaction.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class DebtTransaction {
  final String from;
  final String to;
  final double amount;

  const DebtTransaction({required this.from, required this.to, required this.amount});

  factory DebtTransaction.fromJson(Map<String, dynamic> json) => DebtTransaction(
        from: json['from'] as String,
        to: json['to'] as String,
        amount: (json['amount'] as num).toDouble(),
      );
}
