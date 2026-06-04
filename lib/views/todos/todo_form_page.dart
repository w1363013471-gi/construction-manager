import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/todo_item.dart';
import '../../viewmodels/todo_viewmodel.dart';
import '../../core/utils/uuid_utils.dart';

class TodoFormPage extends StatefulWidget {
  final String? projectId;

  const TodoFormPage({super.key, this.projectId});

  @override
  State<TodoFormPage> createState() => _TodoFormPageState();
}

class _TodoFormPageState extends State<TodoFormPage> {
  final _titleController = TextEditingController();
  int _priority = 1;
  DateTime? _dueDate;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _dueDate = picked);
    }
  }

  Future<void> _save(WidgetRef ref) async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入待办标题')),
      );
      return;
    }

    final todo = TodoItem(
      id: UuidUtils.generate(),
      projectId: widget.projectId,
      title: title,
      dueDate: _dueDate?.toIso8601String(),
      priority: _priority,
      isCompleted: false,
      createdAt: DateTime.now().toIso8601String(),
      updatedAt: DateTime.now().toIso8601String(),
    );

    await ref.read(todoViewModelProvider.notifier).addTodo(todo);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('待办已添加')),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('新增待办'),
            actions: [
              TextButton(
                onPressed: () => _save(ref),
                child: const Text('保存'),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                TextField(
                  controller: _titleController,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: '待办内容',
                    hintText: '输入待办事项...',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 20),

                // Priority
                Text(
                  '优先级',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _PriorityChip(
                      label: '低',
                      color: Colors.grey,
                      selected: _priority == 0,
                      onTap: () => setState(() => _priority = 0),
                    ),
                    const SizedBox(width: 8),
                    _PriorityChip(
                      label: '中',
                      color: Colors.orange,
                      selected: _priority == 1,
                      onTap: () => setState(() => _priority = 1),
                    ),
                    const SizedBox(width: 8),
                    _PriorityChip(
                      label: '高',
                      color: Colors.red,
                      selected: _priority == 2,
                      onTap: () => setState(() => _priority = 2),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Due date
                Text(
                  '截止日期',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: _pickDate,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade400),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _dueDate != null
                              ? '${_dueDate!.year}-${_dueDate!.month.toString().padLeft(2, '0')}-${_dueDate!.day.toString().padLeft(2, '0')}'
                              : '不设置',
                          style: TextStyle(
                            color: _dueDate != null ? null : Colors.grey,
                          ),
                        ),
                        const Icon(Icons.calendar_today, size: 18),
                      ],
                    ),
                  ),
                ),
                if (_dueDate != null) ...[
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => setState(() => _dueDate = null),
                    child: const Text('清除日期'),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PriorityChip extends StatelessWidget {
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _PriorityChip({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: color.withOpacity(0.2),
      labelStyle: TextStyle(
        color: selected ? color : null,
        fontWeight: selected ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }
}
