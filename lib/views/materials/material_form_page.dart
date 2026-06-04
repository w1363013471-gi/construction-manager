import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_enums.dart';

class MaterialFormPage extends StatefulWidget {
  final String? projectId;
  final String? materialId;

  const MaterialFormPage({super.key, this.projectId, this.materialId});

  @override
  State<MaterialFormPage> createState() => _MaterialFormPageState();
}

class _MaterialFormPageState extends State<MaterialFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _specController = TextEditingController();
  final _dimensionsController = TextEditingController();
  final _quantityController = TextEditingController();
  final _supplierController = TextEditingController();
  final _supplierPhoneController = TextEditingController();
  final _notesController = TextEditingController();

  String? _selectedProjectId;
  String _category = 'other';
  String _status = 'pendingMeasure';
  DateTime? _orderDate;
  DateTime? _arrivalDate;
  DateTime? _installDate;
  bool _isLoading = false;

  bool get isEditMode => widget.materialId != null;

  final List<Map<String, String>> _projects = [
    {'id': 'p1', 'name': '阳光花园1-101'},
    {'id': 'p2', 'name': '翡翠湾2-303'},
  ];

  @override
  void initState() {
    super.initState();
    if (widget.projectId != null) {
      _selectedProjectId = widget.projectId;
    }
    if (isEditMode) {
      _loadOrder();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _specController.dispose();
    _dimensionsController.dispose();
    _quantityController.dispose();
    _supplierController.dispose();
    _supplierPhoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadOrder() async {
    setState(() => _isLoading = true);
    // TODO: Replace with ViewModel/Repository call
    await Future.delayed(const Duration(milliseconds: 300));
    _nameController.text = '定制衣柜';
    _specController.text = '2400x1800x600';
    _dimensionsController.text = '2400x1800';
    _quantityController.text = '2';
    _supplierController.text = '尚品宅配';
    _supplierPhoneController.text = '400-800-8888';
    _category = 'customCabinet';
    _status = 'ordered';
    _orderDate = DateTime(2026, 5, 15);
    _arrivalDate = DateTime(2026, 6, 1);
    setState(() => _isLoading = false);
  }

  Future<void> _pickDate(ValueSetter<DateTime?> onSet) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => onSet(picked));
    }
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return '请选择';
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    // TODO: Replace with ViewModel save call
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('保存成功')),
    );
    if (context.canPop()) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditMode ? '编辑下料' : '新增下料'),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('保存'),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<String>(
                      value: _selectedProjectId,
                      decoration: const InputDecoration(
                        labelText: '工地',
                        prefixIcon: Icon(Icons.construction_outlined),
                      ),
                      items: _projects.map((p) {
                        return DropdownMenuItem(
                          value: p['id'],
                          child: Text(p['name']!),
                        );
                      }).toList(),
                      onChanged: (v) =>
                          setState(() => _selectedProjectId = v),
                      validator: (v) => v == null ? '请选择工地' : null,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _category,
                      decoration: const InputDecoration(
                        labelText: '分类',
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      items: MaterialCategory.values.map((c) {
                        return DropdownMenuItem(
                          value: c.name,
                          child: Text(c.label),
                        );
                      }).toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _category = v);
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: '材料名称',
                        hintText: '请输入材料名称',
                        prefixIcon: Icon(Icons.label_outline),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? '请输入材料名称'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _specController,
                      decoration: const InputDecoration(
                        labelText: '规格',
                        hintText: '如 2400x1800x600',
                        prefixIcon: Icon(Icons.straighten_outlined),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _dimensionsController,
                      decoration: const InputDecoration(
                        labelText: '尺寸',
                        hintText: '如 2400x1800',
                        prefixIcon: Icon(Icons.aspect_ratio_outlined),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _quantityController,
                      decoration: const InputDecoration(
                        labelText: '数量',
                        hintText: '请输入数量',
                        prefixIcon: Icon(Icons.numbers_outlined),
                      ),
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _supplierController,
                      decoration: const InputDecoration(
                        labelText: '供应商',
                        hintText: '请输入供应商名称',
                        prefixIcon: Icon(Icons.store_outlined),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _supplierPhoneController,
                      decoration: const InputDecoration(
                        labelText: '联系电话',
                        hintText: '供应商电话',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 16),

                    // Date pickers
                    _DatePickerTile(
                      label: '下单日期',
                      valueText: _formatDate(_orderDate),
                      onTap: () =>
                          _pickDate((d) => _orderDate = d),
                    ),
                    const SizedBox(height: 8),
                    _DatePickerTile(
                      label: '到货日期',
                      valueText: _formatDate(_arrivalDate),
                      onTap: () =>
                          _pickDate((d) => _arrivalDate = d),
                    ),
                    const SizedBox(height: 8),
                    _DatePickerTile(
                      label: '安装日期',
                      valueText: _formatDate(_installDate),
                      onTap: () =>
                          _pickDate((d) => _installDate = d),
                    ),
                    const SizedBox(height: 16),

                    DropdownButtonFormField<String>(
                      value: _status,
                      decoration: const InputDecoration(
                        labelText: '状态',
                        prefixIcon: Icon(Icons.flag_outlined),
                      ),
                      items: OrderStatus.values.map((s) {
                        return DropdownMenuItem(
                          value: s.name,
                          child: Text(s.label),
                        );
                      }).toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _status = v);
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
                      onPressed: _save,
                      child: Text(isEditMode ? '更新' : '保存'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _DatePickerTile extends StatelessWidget {
  final String label;
  final String valueText;
  final VoidCallback onTap;

  const _DatePickerTile({
    required this.label,
    required this.valueText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.calendar_today_outlined),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: Text(
          valueText,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: valueText == '请选择'
                ? theme.textTheme.bodySmall?.color
                : null,
          ),
        ),
      ),
    );
  }
}
