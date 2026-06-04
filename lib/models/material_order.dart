import 'dart:convert';

class MaterialOrder {
  final String id;
  final String projectId;
  final String category;
  final String materialName;
  final String? specification;
  final String? dimensions;
  final double? quantity;
  final String? supplier;
  final String? supplierPhone;
  final String? orderDate;
  final String? arrivalDate;
  final String? installDate;
  final String status;
  final List<String>? photos;
  final List<String>? attachments;
  final String? notes;
  final String createdAt;
  final String updatedAt;

  MaterialOrder({
    required this.id,
    required this.projectId,
    required this.category,
    required this.materialName,
    this.specification,
    this.dimensions,
    this.quantity,
    this.supplier,
    this.supplierPhone,
    this.orderDate,
    this.arrivalDate,
    this.installDate,
    this.status = 'pendingMeasure',
    this.photos,
    this.attachments,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MaterialOrder.fromMap(Map<String, dynamic> map) {
    List<String>? parseJsonList(dynamic value) {
      if (value == null) return null;
      if (value is List) return value.cast<String>();
      if (value is String) {
        try {
          final decoded = jsonDecode(value);
          if (decoded is List) return decoded.cast<String>();
        } catch (_) {}
      }
      return null;
    }

    return MaterialOrder(
      id: map['id'] as String,
      projectId: map['project_id'] as String,
      category: map['category'] as String,
      materialName: map['material_name'] as String,
      specification: map['specification'] as String?,
      dimensions: map['dimensions'] as String?,
      quantity: (map['quantity'] as num?)?.toDouble(),
      supplier: map['supplier'] as String?,
      supplierPhone: map['supplier_phone'] as String?,
      orderDate: map['order_date'] as String?,
      arrivalDate: map['arrival_date'] as String?,
      installDate: map['install_date'] as String?,
      status: (map['status'] as String?) ?? 'pendingMeasure',
      photos: parseJsonList(map['photos']),
      attachments: parseJsonList(map['attachments']),
      notes: map['notes'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'project_id': projectId,
      'category': category,
      'material_name': materialName,
      'specification': specification,
      'dimensions': dimensions,
      'quantity': quantity,
      'supplier': supplier,
      'supplier_phone': supplierPhone,
      'order_date': orderDate,
      'arrival_date': arrivalDate,
      'install_date': installDate,
      'status': status,
      'photos': photos != null ? jsonEncode(photos) : null,
      'attachments': attachments != null ? jsonEncode(attachments) : null,
      'notes': notes,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  MaterialOrder copyWith({
    String? id,
    String? projectId,
    String? category,
    String? materialName,
    String? specification,
    String? dimensions,
    double? quantity,
    String? supplier,
    String? supplierPhone,
    String? orderDate,
    String? arrivalDate,
    String? installDate,
    String? status,
    List<String>? photos,
    List<String>? attachments,
    String? notes,
    String? createdAt,
    String? updatedAt,
  }) {
    return MaterialOrder(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      category: category ?? this.category,
      materialName: materialName ?? this.materialName,
      specification: specification ?? this.specification,
      dimensions: dimensions ?? this.dimensions,
      quantity: quantity ?? this.quantity,
      supplier: supplier ?? this.supplier,
      supplierPhone: supplierPhone ?? this.supplierPhone,
      orderDate: orderDate ?? this.orderDate,
      arrivalDate: arrivalDate ?? this.arrivalDate,
      installDate: installDate ?? this.installDate,
      status: status ?? this.status,
      photos: photos ?? this.photos,
      attachments: attachments ?? this.attachments,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
