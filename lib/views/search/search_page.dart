import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../widgets/common/empty_state.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _searchController = TextEditingController();
  String _query = '';
  bool _hasSearched = false;

  // Placeholder search results
  List<Map<String, dynamic>> get _projectResults {
    if (!_hasSearched || _query.isEmpty) return [];
    final all = [
      {
        'title': '阳光花园1-101',
        'subtitle': '施工中  |  张先生',
        'type': 'project',
        'id': 'p1',
      },
      {
        'title': '翡翠湾2-303',
        'subtitle': '待开工  |  李女士',
        'type': 'project',
        'id': 'p2',
      },
      {
        'title': '碧桂园5-201',
        'subtitle': '已完工  |  王先生',
        'type': 'project',
        'id': 'p3',
      },
    ];
    return all.where((r) {
      return (r['title'] as String).contains(_query) ||
          (r['subtitle'] as String).contains(_query);
    }).toList();
  }

  List<Map<String, dynamic>> get _workerResults {
    if (!_hasSearched || _query.isEmpty) return [];
    final all = [
      {
        'title': '张师傅',
        'subtitle': '水电工  |  138****1111',
        'type': 'worker',
        'id': 'w1',
      },
      {
        'title': '李师傅',
        'subtitle': '瓦工  |  138****2222',
        'type': 'worker',
        'id': 'w2',
      },
      {
        'title': '王师傅',
        'subtitle': '木工  |  138****3333',
        'type': 'worker',
        'id': 'w3',
      },
    ];
    return all.where((r) {
      return (r['title'] as String).contains(_query) ||
          (r['subtitle'] as String).contains(_query);
    }).toList();
  }

  List<Map<String, dynamic>> get _materialResults {
    if (!_hasSearched || _query.isEmpty) return [];
    final all = [
      {
        'title': '定制衣柜',
        'subtitle': '定制柜  |  2400x1800x600  |  尚品宅配',
        'type': 'material',
        'id': 'm1',
      },
      {
        'title': '实木复合门',
        'subtitle': '木门  |  900x2100  |  TATA木门',
        'type': 'material',
        'id': 'm2',
      },
    ];
    return all.where((r) {
      final title = r['title'] as String;
      final subtitle = r['subtitle'] as String;
      return title.contains(_query) || subtitle.contains(_query);
    }).toList();
  }

  bool get _hasResults =>
      _projectResults.isNotEmpty ||
      _workerResults.isNotEmpty ||
      _materialResults.isNotEmpty;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch(String value) {
    setState(() {
      _query = value;
      _hasSearched = true;
    });
  }

  void _onResultTap(Map<String, dynamic> result) {
    final type = result['type'] as String;
    final id = result['id'] as String;
    switch (type) {
      case 'project':
        context.push('/projects/$id');
        break;
      case 'worker':
        context.push('/workers/$id/edit');
        break;
      case 'material':
        context.push('/materials/$id/edit');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          autofocus: true,
          style: theme.textTheme.bodyLarge,
          decoration: InputDecoration(
            hintText: '搜索工地、工人、材料...',
            border: InputBorder.none,
            filled: false,
            hintStyle: theme.textTheme.bodyLarge?.copyWith(
              color: theme.textTheme.bodySmall?.color,
            ),
          ),
          onChanged: _onSearch,
        ),
        actions: [
          if (_query.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                _searchController.clear();
                setState(() {
                  _query = '';
                  _hasSearched = false;
                });
              },
            ),
        ],
      ),
      body: !_hasSearched || _query.isEmpty
          ? const EmptyState(
              icon: Icons.search_outlined,
              title: '输入关键词开始搜索',
              subtitle: '支持搜索工地、工人、材料',
            )
          : !_hasResults
              ? const EmptyState(
                  icon: Icons.search_off_outlined,
                  title: '未找到结果',
                  subtitle: '请尝试其他关键词',
                )
              : ListView(
                  padding: const EdgeInsets.only(bottom: 16),
                  children: [
                    if (_projectResults.isNotEmpty)
                      _SearchResultSection(
                        title: '工地',
                        icon: Icons.construction_outlined,
                        results: _projectResults,
                        onTap: _onResultTap,
                      ),
                    if (_workerResults.isNotEmpty)
                      _SearchResultSection(
                        title: '工人',
                        icon: Icons.person_outline,
                        results: _workerResults,
                        onTap: _onResultTap,
                      ),
                    if (_materialResults.isNotEmpty)
                      _SearchResultSection(
                        title: '材料',
                        icon: Icons.inventory_2_outlined,
                        results: _materialResults,
                        onTap: _onResultTap,
                      ),
                  ],
                ),
    );
  }
}

class _SearchResultSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Map<String, dynamic>> results;
  final Function(Map<String, dynamic>) onTap;

  const _SearchResultSection({
    required this.title,
    required this.icon,
    required this.results,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              Icon(icon, size: 18, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '(${results.length})',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
        ...results.map((r) => ListTile(
              leading: CircleAvatar(
                radius: 18,
                backgroundColor:
                    theme.colorScheme.primary.withOpacity(0.1),
                child: Icon(icon, size: 18, color: theme.colorScheme.primary),
              ),
              title: Text(r['title'] as String),
              subtitle: Text(r['subtitle'] as String),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => onTap(r),
            )),
        const Divider(indent: 16, endIndent: 16),
      ],
    );
  }
}
