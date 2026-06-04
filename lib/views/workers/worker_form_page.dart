import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/worker.dart';
import '../../core/constants/app_enums.dart';
import '../../core/utils/uuid_utils.dart';
import '../../core/utils/date_utils.dart' as date_utils;
import '../../viewmodels/providers/repository_providers.dart';
import '../../viewmodels/worker_list_viewmodel.dart';

class WorkerFormPage extends ConsumerStatefulWidget {
  final String? workerId;

  const WorkerFormPage({super.key, this.workerId});

  @override
  ConsumerState<WorkerFormPage> createState() => _WorkerFormPageState();
}

class _WorkerFormPageState extends ConsumerState<WorkerFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _notesController = TextEditingController();
  String _trade = 'other';
  bool _isLoading = false;

  bool get isEditMode => widget.workerId != null;

  @override
  void dispose() {
    _nameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final repo = ref.read(workerRepositoryProvider);
      final now = date_utils.AppDateUtils.now();

      if (isEditMode) {
        final existing = await repo.getById(widget.workerId!);
        if (existing != null) {
          await repo.update(existing.copyWith(
            name: _nameController.text.trim(),
            trade: _trade,
            notes: _notesController.text.trim(),
            updatedAt: now,
          ));
        }
      } else {
        final worker = Worker(
          id: UuidUtils.generate(),
          name: _nameController.text.trim(),
          trade: _trade,
          notes: _notesController.text.trim(),
          createdAt: now,
          updatedAt: now,
        );
        await repo.insert(worker);
      }

      // Refresh worker list
      ref.invalidate(workerListViewModelProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('保存成功')),
        );
        if (context.canPop()) {
          context.pop();
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('保存失败: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditMode ? '编辑工人' : '添加工人'),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _save,
            child: _isLoading
                ? const SizedBox(
                    width: 18, height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('保存'),
          ),
        ],
      ),
      body: _isLoading && isEditMode
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: '姓名',
                        hintText: '请输入工人姓名',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? '请输入姓名' : null,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _trade,
                      decoration: const InputDecoration(
                        labelText: '工种',
                        prefixIcon: Icon(Icons.engineering_outlined),
                      ),
                      items: Trade.values.map((t) {
                        return DropdownMenuItem(
                          value: t.name,
                          child: Text(t.label),
                        );
                      }).toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _trade = v);
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _notesController,
                      decoration: const InputDecoration(
                        labelText: '备注',
                        hintText: '备注信息（可选）',
                        prefixIcon: Icon(Icons.notes_outlined),
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _save,
                      child: Text(isEditMode ? '更新' : '保存'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
