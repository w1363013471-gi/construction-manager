import 'dart:io';
import 'package:flutter/material.dart';
import '../models/photo.dart';

class PhotoThumbnail extends StatelessWidget {
  final Photo photo;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const PhotoThumbnail({
    super.key,
    required this.photo,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final file = File(photo.localPath);
    final fileExists = file.existsSync();

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: fileExists
                ? Image.file(
                    file,
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _placeholder(context),
                  )
                : _placeholder(context),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [Colors.black54, Colors.transparent],
                ),
              ),
              child: Text(
                photo.takenAt != null && photo.takenAt!.length >= 10
                    ? photo.takenAt!.substring(0, 10)
                    : '',
                style: const TextStyle(color: Colors.white, fontSize: 11),
              ),
            ),
          ),
          if (onDelete != null)
            Positioned(
              top: 2,
              right: 2,
              child: GestureDetector(
                onTap: onDelete,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.black45,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, size: 16, color: Colors.white),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _placeholder(BuildContext context) {
    return Container(
      color: Theme.of(context).disabledColor.withOpacity(0.2),
      child: Icon(Icons.image, color: Theme.of(context).disabledColor),
    );
  }
}
