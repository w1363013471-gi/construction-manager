class TodoItem {
  final String id;
  final String? projectId;
  final String title;
  final String? content;
  final String? dueDate;
  final int priority;
  final bool isCompleted;
  final String createdAt;
  final String updatedAt;

  TodoItem({
    required this.id,
    this.projectId,
    required this.title,
    this.content,
    this.dueDate,
    this.priority = 1,
    this.isCompleted = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory TodoItem.fromMap(Map<String, dynamic> map) {
    return TodoItem(
      id: map['id'] as String,
      projectId: map['project_id'] as String?,
      title: map['title'] as String,
      content: map['content'] as String?,
      dueDate: map['due_date'] as String?,
      priority: (map['priority'] as num?)?.toInt() ?? 1,
      isCompleted: (map['is_completed'] as num?)?.toInt() == 1,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'project_id': projectId,
      'title': title,
      'content': content,
      'due_date': dueDate,
      'priority': priority,
      'is_completed': isCompleted ? 1 : 0,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  TodoItem copyWith({
    String? id,
    String? projectId,
    String? title,
    String? content,
    String? dueDate,
    int? priority,
    bool? isCompleted,
    String? createdAt,
    String? updatedAt,
  }) {
    return TodoItem(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      title: title ?? this.title,
      content: content ?? this.content,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
