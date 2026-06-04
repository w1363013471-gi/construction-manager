import '../../models/progress_node.dart';
import '../../core/utils/uuid_utils.dart';
import '../../core/utils/date_utils.dart';
import '../dao/progress_node_dao.dart';

class ProgressRepository {
  final ProgressNodeDao _dao;

  ProgressRepository(this._dao);

  Future<List<ProgressNode>> getByProjectId(String projectId) async {
    final maps = await _dao.getByProjectId(projectId);
    return maps.map((m) => ProgressNode.fromMap(m)).toList();
  }

  Future<ProgressNode?> getById(String id) async {
    final map = await _dao.getById(id);
    return map != null ? ProgressNode.fromMap(map) : null;
  }

  Future<ProgressNode> update(ProgressNode node) async {
    final toUpdate = node.copyWith(updatedAt: AppDateUtils.now());
    await _dao.update(toUpdate.toMap());
    return toUpdate;
  }

  Future<void> deleteByProjectId(String id) async {
    await _dao.deleteByProjectId(id);
  }
}
