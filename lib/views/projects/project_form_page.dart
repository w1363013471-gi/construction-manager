import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../models/project.dart';
import '../../viewmodels/providers/repository_providers.dart';
import '../../viewmodels/project_list_viewmodel.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_enums.dart';
import '../../core/utils/uuid_utils.dart';
import '../../core/utils/date_utils.dart' as date_utils;

class ProjectFormPage extends ConsumerStatefulWidget {
  final String? projectId;

  const ProjectFormPage({super.key, this.projectId});

  @override
  ConsumerState<ProjectFormPage> createState() => _ProjectFormPageState();
}

class _ProjectFormPageState extends ConsumerState<ProjectFormPage> {
  late Project _project;
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  bool get _isEditMode => widget.projectId != null;

  @override
  void initState() {
    super.initState();
    _project = Project(
      id: '',
      communityName: '',
      buildingNumber: '',
      unitNumber: '',
      roomNumber: '',
      ownerName: '',
      ownerPhone: '',
      status: 'pending',
      createdAt: date_utils.AppDateUtils.now(),
      updatedAt: date_utils.AppDateUtils.now(),
    );

    if (_isEditMode) {
      _loadProject();
    }
  }

  Future<void> _loadProject() async {
    setState(() => _isLoading = true);
    try {
      final repo = ref.read(projectRepositoryProvider);
      final project = await repo.getById(widget.projectId!);
      if (project != null && mounted) {
        setState(() {
          _project = project;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => _isLoading = true);
    try {
      final repo = ref.read(projectRepositoryProvider);
      final now = date_utils.AppDateUtils.now();

      if (_isEditMode) {
        await repo.update(_project.copyWith(updatedAt: now));
      } else {
        final newProject = _project.copyWith(
          id: UuidUtils.generate(),
          createdAt: now,
          updatedAt: now,
        );
        await repo.insert(newProject);
      }

      if (mounted) {
        ref.invalidate(projectListViewModelProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(AppStrings.saveSuccess)),
        );
        context.pop();
      }
    } catch (e, stackTrace) {
      debugPrint('保存失败: $e\n$stackTrace');
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('保存失败: $e')),
        );
      }
    }
  }

  Future<void> _pickDate(bool isStart) async {
    final initialDate = DateTime.tryParse(
          isStart ? (_project.startDate ?? '') : (_project.expectedEndDate ?? ''),
        ) ??
        DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (picked != null) {
      final iso = picked.toIso8601String();
      setState(() {
        if (isStart) {
          _project = _project.copyWith(startDate: iso);
        } else {
          _project = _project.copyWith(expectedEndDate: iso);
        }
      });
    }
  }

  String _formatDate(String? iso) {
    if (iso == null || iso.isEmpty) return '点击选择';
    return date_utils.AppDateUtils.format(iso);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = _isEditMode;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? AppStrings.editProject : AppStrings.newProject),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _save,
            child: _isLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text(AppStrings.save),
          ),
        ],
      ),
      body: _isLoading && isEdit
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '基本信息',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),

                    // 小区名称
                    TextFormField(
                      initialValue: _project.communityName,
                      decoration:
                          const InputDecoration(labelText: AppStrings.communityName),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? AppStrings.required : null,
                      onSaved: (v) =>
                          _project = _project.copyWith(communityName: v?.trim() ?? ''),
                    ),
                    const SizedBox(height: 12),

                    // 建筑面积
                    TextFormField(
                      initialValue: _project.buildingArea?.toString() ?? '',
                      decoration: const InputDecoration(
                        labelText: AppStrings.buildingArea,
                        suffixText: '㎡',
                      ),
                      keyboardType: TextInputType.number,
                      onSaved: (v) => _project = _project.copyWith(
                          buildingArea: double.tryParse(v ?? '')),
                    ),
                    const SizedBox(height: 12),

                    // 开工日期
                    InkWell(
                      onTap: () => _pickDate(true),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: AppStrings.startDate,
                          suffixIcon: Icon(Icons.calendar_today, size: 18),
                        ),
                        child: Text(_formatDate(_project.startDate)),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // 预计完工日期
                    InkWell(
                      onTap: () => _pickDate(false),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: AppStrings.expectedEndDate,
                          suffixIcon: Icon(Icons.calendar_today, size: 18),
                        ),
                        child: Text(_formatDate(_project.expectedEndDate)),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // 项目状态
                    DropdownButtonFormField<String>(
                      value: _project.status,
                      decoration: const InputDecoration(
                          labelText: AppStrings.status),
                      items: ProjectStatus.values.map((s) {
                        return DropdownMenuItem(
                          value: s.name,
                          child: Text(s.label),
                        );
                      }).toList(),
                      onChanged: (v) {
                        if (v != null) {
                          setState(
                              () => _project = _project.copyWith(status: v));
                        }
                      },
                    ),
                    const SizedBox(height: 12),

                    // 备注
                    TextFormField(
                      initialValue: _project.notes ?? '',
                      decoration:
                          const InputDecoration(labelText: AppStrings.notes),
                      maxLines: 3,
                      onSaved: (v) =>
                          _project = _project.copyWith(notes: v?.trim() ?? ''),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
