import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../models/toilet_distance.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/loading_indicator.dart';

class ToiletDistancePage extends StatefulWidget {
  final String projectId;

  const ToiletDistancePage({super.key, required this.projectId});

  @override
  State<ToiletDistancePage> createState() => _ToiletDistancePageState();
}

class _ToiletDistancePageState extends State<ToiletDistancePage> {
  List<ToiletDistance> _records = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRecords();
  }

  Future<void> _loadRecords() async {
    setState(() => _isLoading = true);
    // TODO: Replace with ViewModel/Repository call
    await Future.delayed(const Duration(milliseconds: 300));
    _records = [
      ToiletDistance(
        id: '1',
        projectId: widget.projectId,
        bathroomName: '主卫',
        distance: 305.0,
        photos: ['/photos/t1.jpg', '/photos/t2.jpg'],
        notes: '标准305坑距',
        createdAt: DateTime.now().toIso8601String(),
        updatedAt: DateTime.now().toIso8601String(),
      ),
      ToiletDistance(
        id: '2',
        projectId: widget.projectId,
        bathroomName: '次卫',
        distance: 400.0,
        photos: null,
        notes: '400坑距，需注意',
        createdAt: DateTime.now().toIso8601String(),
        updatedAt: DateTime.now().toIso8601String(),
      ),
    ];
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('马桶坑距'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: '添加坑距记录',
            onPressed: () {
              // TODO: Navigate to toilet distance form
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('添加坑距记录功能开发中')),
              );
            },
          ),
        ],
      ),
      body: _isLoading
          ? const LoadingIndicator(message: '加载中...')
          : _records.isEmpty
              ? EmptyState(
                  icon: Icons.square_foot_outlined,
                  title: '暂无坑距记录',
                  subtitle: '点击右上角添加记录',
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 16),
                  itemCount: _records.length,
                  itemBuilder: (context, index) {
                    final record = _records[index];
                    return _ToiletDistanceCard(record: record);
                  },
                ),
    );
  }
}

class _ToiletDistanceCard extends StatelessWidget {
  final ToiletDistance record;

  const _ToiletDistanceCard({required this.record});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasPhotos = record.photos != null && record.photos!.isNotEmpty;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.bathtub_outlined, size: 18),
                const SizedBox(width: 8),
                Text(
                  record.bathroomName,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  '${record.distance?.toStringAsFixed(0) ?? '--'} mm',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            if (record.notes != null) ...[
              const SizedBox(height: 6),
              Text(
                record.notes!,
                style: theme.textTheme.bodySmall,
              ),
            ],
            if (hasPhotos) ...[
              const SizedBox(height: 8),
              SizedBox(
                height: 64,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: record.photos!.length,
                  itemBuilder: (context, index) {
                    return Container(
                      width: 64,
                      height: 64,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(Icons.image, color: Colors.grey),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
