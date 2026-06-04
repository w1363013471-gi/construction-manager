import 'dart:convert';

class Project {
  final String id;
  final String communityName;
  final String buildingNumber;
  final String unitNumber;
  final String roomNumber;
  final String ownerName;
  final String ownerPhone;
  final double? buildingArea;
  final double? interiorArea;
  final String? startDate;
  final String? expectedEndDate;
  final String? actualEndDate;
  final String status;
  final String? notes;
  final String createdAt;
  final String updatedAt;

  String get name => '$communityName $buildingNumber-$unitNumber-$roomNumber';

  Project({
    required this.id,
    required this.communityName,
    required this.buildingNumber,
    required this.unitNumber,
    required this.roomNumber,
    required this.ownerName,
    required this.ownerPhone,
    this.buildingArea,
    this.interiorArea,
    this.startDate,
    this.expectedEndDate,
    this.actualEndDate,
    this.status = 'pending',
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Project.fromMap(Map<String, dynamic> map) {
    return Project(
      id: map['id'] as String,
      communityName: map['community_name'] as String,
      buildingNumber: map['building_number'] as String,
      unitNumber: map['unit_number'] as String,
      roomNumber: map['room_number'] as String,
      ownerName: map['owner_name'] as String,
      ownerPhone: map['owner_phone'] as String,
      buildingArea: (map['building_area'] as num?)?.toDouble(),
      interiorArea: (map['interior_area'] as num?)?.toDouble(),
      startDate: map['start_date'] as String?,
      expectedEndDate: map['expected_end_date'] as String?,
      actualEndDate: map['actual_end_date'] as String?,
      status: (map['status'] as String?) ?? 'pending',
      notes: map['notes'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'community_name': communityName,
      'building_number': buildingNumber,
      'unit_number': unitNumber,
      'room_number': roomNumber,
      'owner_name': ownerName,
      'owner_phone': ownerPhone,
      'building_area': buildingArea,
      'interior_area': interiorArea,
      'start_date': startDate,
      'expected_end_date': expectedEndDate,
      'actual_end_date': actualEndDate,
      'status': status,
      'notes': notes,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  Project copyWith({
    String? id,
    String? communityName,
    String? buildingNumber,
    String? unitNumber,
    String? roomNumber,
    String? ownerName,
    String? ownerPhone,
    double? buildingArea,
    double? interiorArea,
    String? startDate,
    String? expectedEndDate,
    String? actualEndDate,
    String? status,
    String? notes,
    String? createdAt,
    String? updatedAt,
  }) {
    return Project(
      id: id ?? this.id,
      communityName: communityName ?? this.communityName,
      buildingNumber: buildingNumber ?? this.buildingNumber,
      unitNumber: unitNumber ?? this.unitNumber,
      roomNumber: roomNumber ?? this.roomNumber,
      ownerName: ownerName ?? this.ownerName,
      ownerPhone: ownerPhone ?? this.ownerPhone,
      buildingArea: buildingArea ?? this.buildingArea,
      interiorArea: interiorArea ?? this.interiorArea,
      startDate: startDate ?? this.startDate,
      expectedEndDate: expectedEndDate ?? this.expectedEndDate,
      actualEndDate: actualEndDate ?? this.actualEndDate,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
