import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/work_report.dart';
import '../../core/constants/app_enums.dart';
import '../../core/utils/uuid_utils.dart';
import '../../core/utils/date_utils.dart' as du;
import '../../viewmodels/project_list_viewmodel.dart';
import '../../viewmodels/worker_list_viewmodel.dart';
import '../../viewmodels/providers/repository_providers.dart';

class ReportFormPage extends ConsumerStatefulWidget {
  final String? projectId;
  final String? reportId;

  const ReportFormPage({super.key, this.projectId, this.reportId});

  @override
  ConsumerState<ReportFormPage> createState() => _ReportFormPageState();
}

class _ReportFormPageState extends ConsumerState<ReportFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();

  String? _selectedProjectId;
  String? _selectedWorkerId;
  String _trade = 'other';
  DateTime _selectedDate = DateTime.now();
  bool _isSaving = false;

  bool get isEditMode => widget.reportId != null;

  @override
  void initState() {
    super.initState();
    if (widget.projectId != null) {
      _selectedProjectId = widget.projectId;
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      final repo = ref.read(workReportRepositoryProvider);
      final now = du.AppDateUtils.now();

      final report = WorkReport(
        id: widget.reportId ?? UuidUtils.generate(),
        projectId: _selectedProjectId!,
        workerId: _selectedWorkerId!,
        trade: _trade,
        reportDate:
            '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}',
        description: _descriptionController.text.trim(),
        amount: double.tryParse(_amountController.text.trim()) ?? 0,
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        createdAt: now,
        updatedAt: now,
      );

      if (isEditMode) {
        await repo.update(report);
      } else {
        await repo.insert(report);
      }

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
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('保存失败: $e')),
        );
      }
    }
  }

  String _tradeLabel(String trade) {
    try {
      return Trade.values.firstWhere((t) => t.name == trade).label;
    } catch (_) {
      return trade;
    }
  }

  @override
  Widget build(BuildContext context) {
    final projectsAsync = ref.watch(projectListViewModelProvider);
    final workersAsync = ref.watch(workerListViewModelProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditMode ? '编辑报工' : '新增报工'),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _save,
            child: _isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('保存'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Project dropdown
              projectsAsync.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => Text('加载工地失败: $e'),
                data: (projects) => DropdownButtonFormField<String>(
                  value: _selectedProjectId,
                  decoration: const InputDecoration(
                    labelText: '选择工地',
                    prefixIcon: Icon(Icons.construction_outlined),
                  ),
                  items: projects.map((p) {
                    return DropdownMenuItem(
                      value: p.id,
                      child: Text(p.name),
                    );
                  }).toList(),
                  onChanged: (v) =>
                      setState(() => _selectedProjectId = v),
                  validator: (v) => v == null ? '请选择工地' : null,
                ),
              ),
              const SizedBox(height: 16),

              // Worker dropdown with add button
              workersAsync.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => Text('加载工人失败: $e'),
                data: (workers) => Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: workers.any((w) => w.id == _selectedWorkerId)
                            ? _selectedWorkerId
                            : null,
                        decoration: const InputDecoration(
                          labelText: '选择工人',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        items: workers.map((w) {
                          return DropdownMenuItem(
                            value: w.id,
                            child: Text('${w.name} (${_tradeLabel(w.trade)})'),
                          );
                        }).toList(),
                        onChanged: (v) {
                          setState(() => _selectedWorkerId = v);
                          if (v != null) {
                            final worker = workers.firstWhere(
                                (w) => w.id == v,
                                orElse: () => workers.first);
                            setState(() => _trade = worker.trade);
                          }
                        },
                        validator: (v) => v == null ? '请选择工人' : null,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: IconButton(
                        icon: const Icon(Icons.person_add, color: Colors.blue),
                        tooltip: '添加工人',
                        onPressed: () async {
                          await context.push('/workers/add');
                          // Refresh worker list after adding
                          ref.invalidate(workerListViewModelProvider);
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Trade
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

              // Date
              InkWell(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: '日期',
                    prefixIcon: Icon(Icons.calendar_today_outlined),
                  ),
                  child: Text(
                    '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}',
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Description
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: '工作内容',
                  hintText: '请描述工作内容（如：布线施工、贴砖等）',
                  prefixIcon: Icon(Icons.description_outlined),
                  alignLabelWithHint: true,
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16),

              // Amount
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(
                  labelText: '工费金额',
                  hintText: '请输入工费金额',
                  prefixIcon: Icon(Icons.attach_money_outlined),
                  prefixText: '\u{FFE5} ',
                ),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? '请输入金额' : null,
              ),
              const SizedBox(height: 16),

              // Notes
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: '备注',
                  hintText: '备注信息（可选）',
                  prefixIcon: Icon(Icons.notes_outlined),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 32),

              // Save
              ElevatedButton(
                onPressed: _isSaving ? null : _save,
                child: Text(isEditMode ? '更新报工' : '保存报工'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
