import 'package:sqflite/sqflite.dart';

import '../../models/project.dart';
import '../../models/progress_node.dart';
import '../../core/utils/uuid_utils.dart';
import '../../core/utils/date_utils.dart';
import '../dao/project_dao.dart';
import '../dao/progress_node_dao.dart';
import '../database/database_constants.dart';

class ProjectRepository {
  final ProjectDao _projectDao;
  final ProgressNodeDao _progressNodeDao;
  final Database _db;

  ProjectRepository(this._projectDao, this._progressNodeDao, this._db);

  Future<List<Project>> getAll() async {
    final maps = await _projectDao.getAll();
    return maps.map((m) => Project.fromMap(m)).toList();
  }

  Future<Project?> getById(String id) async {
    final map = await _projectDao.getById(id);
    return map != null ? Project.fromMap(map) : null;
  }

  Future<List<Project>> getByStatus(String status) async {
    final maps = await _projectDao.getByStatus(status);
    return maps.map((m) => Project.fromMap(m)).toList();
  }

  Future<List<Project>> search(String query) async {
    final maps = await _projectDao.search(query);
    return maps.map((m) => Project.fromMap(m)).toList();
  }

  Future<Project> insert(Project project) async {
    final id = project.id.isEmpty ? UuidUtils.generate() : project.id;
    final now = AppDateUtils.now();

    final toInsert = project.copyWith(
      id: id,
      createdAt: project.createdAt.isEmpty ? now : project.createdAt,
      updatedAt: now,
    );

    await _projectDao.insert(toInsert.toMap());

    // Create 9 default progress nodes (one per ProgressNodeType).
    final nodeTypes = [
      'electrical',
      'carpentry',
      'tiling',
      'painting',
      'customCabinet',
      'woodenDoor',
      'metalDoor',
      'baseboard',
      'bathroom',
    ];

    final nodes = <ProgressNode>[];
    for (var i = 0; i < nodeTypes.length; i++) {
      nodes.add(ProgressNode(
        id: UuidUtils.generate(),
        projectId: id,
        nodeType: nodeTypes[i],
        sortOrder: i,
        startedAt: null,
        completedAt: null,
        createdAt: now,
        updatedAt: now,
      ));
    }

    await _progressNodeDao.insertAll(nodes.map((n) => n.toMap()).toList());

    return toInsert;
  }

  Future<Project> update(Project project) async {
    final toUpdate = project.copyWith(updatedAt: AppDateUtils.now());
    await _projectDao.update(toUpdate.toMap());
    return toUpdate;
  }

  Future<void> delete(String id) async {
    await _progressNodeDao.deleteByProjectId(id);
    await _projectDao.delete(id);
  }
}
