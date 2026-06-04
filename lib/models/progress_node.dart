import 'dart:convert';

class ProgressNode {
  final String id;
  final String projectId;
  final String nodeType;
  final int sortOrder;
  final String? startedAt;
  final String? completedAt;
  final String? notes;
  final List<String>? photos;
  final String createdAt;
  final String updatedAt;

  ProgressNode({
    required this.id,
    required this.projectId,
    required this.nodeType,
    required this.sortOrder,
    this.startedAt,
    this.completedAt,
    this.notes,
    this.photos,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ProgressNode.fromMap(Map<String, dynamic> map) {
    List<String>? parsePhotos(dynamic value) {
      if (value == null) return null;
      if (value is List) return value.cast<String>();
      if (value is String) {
        final decoded = jsonDecode(value);
        return (decoded as List).cast<String>();
      }
      return null;
    }

    return ProgressNode(
      id: map['id'] as String,
      projectId: map['project_id'] as String,
      nodeType: map['node_type'] as String,
      sortOrder: map['sort_order'] as int,
      startedAt: map['started_at'] as String?,
      completedAt: map['completed_at'] as String?,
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
      'node_type': nodeType,
      'sort_order': sortOrder,
      'started_at': startedAt,
      'completed_at': completedAt,
      'notes': notes,
      'photos': photos != null ? jsonEncode(photos) : null,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  ProgressNode copyWith({
    String? id,
    String? projectId,
    String? nodeType,
    int? sortOrder,
    String? startedAt,
    String? completedAt,
    String? notes,
    List<String>? photos,
    String? createdAt,
    String? updatedAt,
  }) {
    return ProgressNode(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      nodeType: nodeType ?? this.nodeType,
      sortOrder: sortOrder ?? this.sortOrder,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      notes: notes ?? this.notes,
      photos: photos ?? this.photos,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
