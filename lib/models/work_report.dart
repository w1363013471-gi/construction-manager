import 'dart:convert';

class WorkReport {
  final String id;
  final String projectId;
  final String workerId;
  final String trade;
  final String reportDate;
  final String description;
  final double amount;
  final String? notes;
  final List<String>? photos;
  final String createdAt;
  final String updatedAt;

  WorkReport({
    required this.id,
    required this.projectId,
    required this.workerId,
    required this.trade,
    required this.reportDate,
    required this.description,
    required this.amount,
    this.notes,
    this.photos,
    required this.createdAt,
    required this.updatedAt,
  });

  factory WorkReport.fromMap(Map<String, dynamic> map) {
    List<String>? parsePhotos(dynamic value) {
      if (value == null) return null;
      if (value is List) return value.cast<String>();
      if (value is String) {
        final decoded = jsonDecode(value);
        return (decoded as List).cast<String>();
      }
      return null;
    }

    return WorkReport(
      id: map['id'] as String,
      projectId: map['project_id'] as String,
      workerId: map['worker_id'] as String,
      trade: map['trade'] as String,
      reportDate: map['report_date'] as String,
      description: map['description'] as String,
      amount: (map['amount'] as num).toDouble(),
      notes: map['notes'] as String?,
      photos: parsePhotos(map['photos']),
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'project_id': projectId,
      'worker_id': workerId,
      'trade': trade,
      'report_date': reportDate,
      'description': description,
      'amount': amount,
      'notes': notes,
      'photos': photos != null ? jsonEncode(photos) : null,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  WorkReport copyWith({
    String? id,
    String? projectId,
    String? workerId,
    String? trade,
    String? reportDate,
    String? description,
    double? amount,
    String? notes,
    List<String>? photos,
    String? createdAt,
    String? updatedAt,
  }) {
    return WorkReport(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      workerId: workerId ?? this.workerId,
      trade: trade ?? this.trade,
      reportDate: reportDate ?? this.reportDate,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      notes: notes ?? this.notes,
      photos: photos ?? this.photos,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
