import '../../models/toilet_distance.dart';
import '../../core/utils/uuid_utils.dart';
import '../../core/utils/date_utils.dart';
import '../dao/toilet_distance_dao.dart';

class ToiletRepository {
  final ToiletDistanceDao _dao;

  ToiletRepository(this._dao);

  Future<List<ToiletDistance>> getByProjectId(String projectId) async {
    final maps = await _dao.getByProjectId(projectId);
    return maps.map((m) => ToiletDistance.fromMap(m)).toList();
  }

  Future<ToiletDistance?> getById(String id) async {
    final map = await _dao.getById(id);
    return map != null ? ToiletDistance.fromMap(map) : null;
  }

  Future<List<ToiletDistance>> search(String query) async {
    final maps = await _dao.search(query);
    return maps.map((m) => ToiletDistance.fromMap(m)).toList();
  }

  Future<ToiletDistance> insert(ToiletDistance toiletDistance) async {
    final id = toiletDistance.id.isEmpty ? UuidUtils.generate() : toiletDistance.id;
    final now = AppDateUtils.now();

    final toInsert = toiletDistance.copyWith(
      id: id,
      createdAt: toiletDistance.createdAt.isEmpty ? now : toiletDistance.createdAt,
      updatedAt: now,
    );

    await _dao.insert(toInsert.toMap());
    return toInsert;
  }

  Future<ToiletDistance> update(ToiletDistance toiletDistance) async {
    final toUpdate = toiletDistance.copyWith(updatedAt: AppDateUtils.now());
    await _dao.update(toUpdate.toMap());
    return toUpdate;
  }

  Future<void> delete(String id) async {
    await _dao.delete(id);
  }
}
