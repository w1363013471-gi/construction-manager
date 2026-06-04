import '../../models/photo.dart';
import '../../core/utils/uuid_utils.dart';
import '../../core/utils/date_utils.dart';
import '../dao/photo_dao.dart';

class PhotoRepository {
  final PhotoDao dao;

  PhotoRepository({required this.dao});

  Future<List<Photo>> getByProjectId(String projectId) async {
    final rows = await dao.getByProjectId(projectId);
    return rows.map((m) => Photo.fromMap(m)).toList();
  }

  Future<List<Photo>> getByProjectIdAndCategory(String projectId, String category) async {
    final rows = await dao.getByProjectIdAndCategory(projectId, category);
    return rows.map((m) => Photo.fromMap(m)).toList();
  }

  Future<Photo?> getById(String id) async {
    final row = await dao.getById(id);
    if (row == null) return null;
    return Photo.fromMap(row);
  }

  Future<Photo> insert(Photo photo) async {
    final now = AppDateUtils.now();
    final id = photo.id.isEmpty ? UuidUtils.generate() : photo.id;
    final row = photo.copyWith(
      id: id,
      createdAt: now,
      takenAt: photo.takenAt ?? now,
    ).toMap();
    await dao.insert(row);
    return Photo.fromMap(row);
  }

  Future<Photo> update(Photo photo) async {
    final row = photo.toMap();
    await dao.update(row);
    return Photo.fromMap(row);
  }

  Future<void> delete(String id) async {
    await dao.delete(id);
  }

  Future<void> deleteByProjectId(String projectId) async {
    await dao.deleteByProjectId(projectId);
  }
}
