import 'dart:convert';

class Worker {
  final String id;
  final String name;
  final String? phone;
  final String? bankAccount;
  final String trade;
  final String? notes;
  final String createdAt;
  final String updatedAt;

  Worker({
    required this.id,
    required this.name,
    this.phone,
    this.bankAccount,
    this.trade = 'other',
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Worker.fromMap(Map<String, dynamic> map) {
    return Worker(
      id: map['id'] as String,
      name: map['name'] as String,
      phone: map['phone'] as String?,
      bankAccount: map['bank_account'] as String?,
      trade: (map['trade'] as String?) ?? 'other',
      notes: map['notes'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'bank_account': bankAccount,
      'trade': trade,
      'notes': notes,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  Worker copyWith({
    String? id,
    String? name,
    String? phone,
    String? bankAccount,
    String? trade,
    String? notes,
    String? createdAt,
    String? updatedAt,
  }) {
    return Worker(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      bankAccount: bankAccount ?? this.bankAccount,
      trade: trade ?? this.trade,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
