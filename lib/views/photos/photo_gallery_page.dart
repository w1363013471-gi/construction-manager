import 'package:flutter/material.dart';

import '../../models/photo.dart';
import '../../core/constants/app_enums.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/loading_indicator.dart';

class PhotoGalleryPage extends StatefulWidget {
  final String projectId;

  const PhotoGalleryPage({super.key, required this.projectId});

  @override
  State<PhotoGalleryPage> createState() => _PhotoGalleryPageState();
}

class _PhotoGalleryPageState extends State<PhotoGalleryPage> {
  List<Photo> _photos = [];
  bool _isLoading = true;
  String _filterCategory = 'all';

  @override
  void initState() {
    super.initState();
    _loadPhotos();
  }

  Future<void> _loadPhotos() async {
    setState(() => _isLoading = true);
    // TODO: Replace with ViewModel/Repository call
    await Future.delayed(const Duration(milliseconds: 300));
    _photos = List.generate(
      12,
      (i) => Photo(
        id: '${i + 1}',
        projectId: widget.projectId,
        category: PhotoCategory.values[i % PhotoCategory.values.length].name,
        localPath: '/photos/sample_$i.jpg',
        takenAt: DateTime.now()
            .subtract(Duration(days: i))
            .toIso8601String(),
        notes: '示例照片 ${i + 1}',
        createdAt: DateTime.now().toIso8601String(),
      ),
    );
    setState(() => _isLoading = false);
  }

  String _categoryLabel(String category) {
    try {
      return PhotoCategory.values.firstWhere((c) => c.name == category).label;
    } catch (_) {
      return category;
    }
  }

  List<Photo> get _filteredPhotos {
    if (_filterCategory == 'all') return _photos;
    return _photos.where((p) => p.category == _filterCategory).toList();
  }

  void _viewPhoto(Photo photo) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog.fullscreen(
        child: Stack(
          children: [
            Center(
              child: Container(
                color: Colors.black,
                child: const Icon(
                  Icons.image,
                  size: 120,
                  color: Colors.white54,
                ),
              ),
            ),
            Positioned(
              top: 48,
              left: 16,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Navigator.pop(ctx),
              ),
            ),
            if (photo.notes != null)
              Positioned(
                bottom: 48,
                left: 16,
                right: 16,
                child: Text(
                  photo.notes!,
                  style: const TextStyle(color: Colors.white),
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categories = <Map<String, String>>[
      {'value': 'all', 'label': '全部'},
      ...PhotoCategory.values.map((c) => {
            'value': c.name,
            'label': c.label,
          }),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('照片档案'),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final cat = categories[index];
                final selected = _filterCategory == cat['value'];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(cat['label']!),
                    selected: selected,
                    onSelected: (_) =>
                        setState(() => _filterCategory = cat['value']!),
                    selectedColor: theme.colorScheme.primary,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : null,
                      fontSize: 13,
                    ),
                  ),
                );
              },
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: _isLoading
                ? const LoadingIndicator(message: '加载中...')
                : _filteredPhotos.isEmpty
                    ? EmptyState(
                        icon: Icons.photo_library_outlined,
                        title: '暂无照片',
                        subtitle: '点击右下角按钮添加照片',
                      )
                    : GridView.builder(
                        padding:
                            const EdgeInsets.all(8),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                        itemCount: _filteredPhotos.length,
                        itemBuilder: (context, index) {
                          final photo = _filteredPhotos[index];
                          return _PhotoThumbnail(
                            photo: photo,
                            categoryLabel:
                                _categoryLabel(photo.category),
                            onTap: () => _viewPhoto(photo),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Integrate with image_picker
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('添加照片功能开发中')),
          );
        },
        tooltip: '添加照片',
        child: const Icon(Icons.add_a_photo),
      ),
    );
  }
}

class _PhotoThumbnail extends StatelessWidget {
  final Photo photo;
  final String categoryLabel;
  final VoidCallback onTap;

  const _PhotoThumbnail({
    required this.photo,
    required this.categoryLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              color: Colors.grey.shade300,
              child: const Icon(Icons.image, size: 40, color: Colors.grey),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 4),
                color: Colors.black54,
                child: Text(
                  categoryLabel,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
