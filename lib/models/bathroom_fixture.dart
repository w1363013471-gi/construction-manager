class BathroomFixture {
  final String id;
  final String projectId;
  final String fixtureType;
  final String? brand;
  final String? model;
  final int quantity;
  final String? installStatus;
  final String? notes;
  final String createdAt;
  final String updatedAt;

  BathroomFixture({
    required this.id,
    required this.projectId,
    required this.fixtureType,
    this.brand,
    this.model,
    this.quantity = 1,
    this.installStatus,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory BathroomFixture.fromMap(Map<String, dynamic> map) {
    return BathroomFixture(
      id: map['id'] as String,
      projectId: map['project_id'] as String,
      fixtureType: map['fixture_type'] as String,
      brand: map['brand'] as String?,
      model: map['model'] as String?,
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
      installStatus: map['install_status'] as String?,
      notes: map['notes'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'project_id': projectId,
      'fixture_type': fixtureType,
      'brand': brand,
      'model': model,
      'quantity': quantity,
      'install_status': installStatus,
      'notes': notes,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  BathroomFixture copyWith({
    String? id,
    String? projectId,
    String? fixtureType,
    String? brand,
    String? model,
    int? quantity,
    String? installStatus,
    String? notes,
    String? createdAt,
    String? updatedAt,
  }) {
    return BathroomFixture(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      fixtureType: fixtureType ?? this.fixtureType,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      quantity: quantity ?? this.quantity,
      installStatus: installStatus ?? this.installStatus,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
