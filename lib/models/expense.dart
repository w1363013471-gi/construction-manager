class Expense {
  final String id;
  final String projectId;
  final String category;
  final String description;
  final double amount;
  final String expenseDate;
  final String? notes;
  final String createdAt;

  Expense({
    required this.id,
    required this.projectId,
    required this.category,
    required this.description,
    required this.amount,
    required this.expenseDate,
    this.notes,
    required this.createdAt,
  });

  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'] as String,
      projectId: map['project_id'] as String,
      category: map['category'] as String,
      description: map['description'] as String,
      amount: (map['amount'] as num).toDouble(),
      expenseDate: map['expense_date'] as String,
      notes: map['notes'] as String?,
      createdAt: map['created_at'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'project_id': projectId,
      'category': category,
      'description': description,
      'amount': amount,
      'expense_date': expenseDate,
      'notes': notes,
      'created_at': createdAt,
    };
  }

  Expense copyWith({
    String? id,
    String? projectId,
    String? category,
    String? description,
    double? amount,
    String? expenseDate,
    String? notes,
    String? createdAt,
  }) {
    return Expense(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      category: category ?? this.category,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      expenseDate: expenseDate ?? this.expenseDate,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
