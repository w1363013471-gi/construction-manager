import '../../models/worker.dart';
import '../../core/utils/uuid_utils.dart';
import '../../core/utils/date_utils.dart';
import '../dao/worker_dao.dart';

class WorkerRepository {
  final WorkerDao _dao;

  WorkerRepository(this._dao);

  Future<List<Worker>> getAll() async {
    final maps = await _dao.getAll();
    return maps.map((m) => Worker.fromMap(m)).toList();
  }

  Future<Worker?> getById(String id) async {
    final map = await _dao.getById(id);
    return map != null ? Worker.fromMap(map) : null;
  }

  Future<List<Worker>> getByTrade(String trade) async {
    final maps = await _dao.getByTrade(trade);
    return maps.map((m) => Worker.fromMap(m)).toList();
  }

  Future<List<Worker>> search(String query) async {
    final maps = await _dao.search(query);
    return maps.map((m) => Worker.fromMap(m)).toList();
  }

  Future<Worker> insert(Worker worker) async {
    final id = worker.id.isEmpty ? UuidUtils.generate() : worker.id;
    final now = AppDateUtils.now();

    final toInsert = worker.copyWith(
      id: id,
      createdAt: worker.createdAt.isEmpty ? now : worker.createdAt,
      updatedAt: now,
    );

    await _dao.insert(toInsert.toMap());
    return toInsert;
  }

  Future<Worker> update(Worker worker) async {
    final toUpdate = worker.copyWith(updatedAt: AppDateUtils.now());
    await _dao.update(toUpdate.toMap());
    return toUpdate;
  }

  Future<void> delete(String id) async {
    await _dao.delete(id);
  }
}
