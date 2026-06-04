class Photo {
  final String id;
  final String projectId;
  final String category;
  final String localPath;
  final String? thumbnailPath;
  final String? takenAt;
  final String? notes;
  final String createdAt;

  Photo({
    required this.id,
    required this.projectId,
    required this.category,
    required this.localPath,
    this.thumbnailPath,
    this.takenAt,
    this.notes,
    required this.createdAt,
  });

  factory Photo.fromMap(Map<String, dynamic> map) {
    return Photo(
      id: map['id'] as String,
      projectId: map['project_id'] as String,
      category: map['category'] as String,
      localPath: map['local_path'] as String,
      thumbnailPath: map['thumbnail_path'] as String?,
      takenAt: map['taken_at'] as String?,
      notes: map['notes'] as String?,
      createdAt: map['created_at'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'project_id': projectId,
      'category': category,
      'local_path': localPath,
      'thumbnail_path': thumbnailPath,
      'taken_at': takenAt,
      'notes': notes,
      'created_at': createdAt,
    };
  }

  Photo copyWith({
    String? id,
    String? projectId,
    String? category,
    String? localPath,
    String? thumbnailPath,
    String? takenAt,
    String? notes,
    String? createdAt,
  }) {
    return Photo(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      category: category ?? this.category,
      localPath: localPath ?? this.localPath,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      takenAt: takenAt ?? this.takenAt,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
