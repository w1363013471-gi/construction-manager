import 'dart:convert';

class ToiletDistance {
  final String id;
  final String projectId;
  final String bathroomName;
  final double? distance;
  final List<String>? photos;
  final String? notes;
  final String createdAt;
  final String updatedAt;

  ToiletDistance({
    required this.id,
    required this.projectId,
    required this.bathroomName,
    this.distance,
    this.photos,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ToiletDistance.fromMap(Map<String, dynamic> map) {
    List<String>? parsePhotos(dynamic value) {
      if (value == null) return null;
      if (value is List) return value.cast<String>();
      if (value is String) {
        final decoded = jsonDecode(value);
        return (decoded as List).cast<String>();
      }
      return null;
    }

    return ToiletDistance(
      id: map['id'] as String,
      projectId: map['project_id'] as String,
      bathroomName: map['bathroom_name'] as String,
      distance: (map['distance'] as num?)?.toDouble(),
      photos: parsePhotos(map['photos']),
      notes: map['notes'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'project_id': projectId,
      'bathroom_name': bathroomName,
      'distance': distance,
      'photos': photos != null ? jsonEncode(photos) : null,
      'notes': notes,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  ToiletDistance copyWith({
    String? id,
    String? projectId,
    String? bathroomName,
    double? distance,
    List<String>? photos,
    String? notes,
    String? createdAt,
    String? updatedAt,
  }) {
    return ToiletDistance(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      bathroomName: bathroomName ?? this.bathroomName,
      distance: distance ?? this.distance,
      photos: photos ?? this.photos,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
