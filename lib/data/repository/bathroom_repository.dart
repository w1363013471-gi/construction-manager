import '../../models/bathroom_fixture.dart';
import '../../core/utils/uuid_utils.dart';
import '../../core/utils/date_utils.dart';
import '../dao/bathroom_fixture_dao.dart';

class BathroomRepository {
  final BathroomFixtureDao dao;

  BathroomRepository({required this.dao});

  Future<List<BathroomFixture>> getAll() async {
    final rows = await dao.getAll();
    return rows.map((m) => BathroomFixture.fromMap(m)).toList();
  }

  Future<BathroomFixture?> getById(String id) async {
    final row = await dao.getById(id);
    if (row == null) return null;
    return BathroomFixture.fromMap(row);
  }

  Future<List<BathroomFixture>> getByProjectId(String projectId) async {
    final rows = await dao.getByProjectId(projectId);
    return rows.map((m) => BathroomFixture.fromMap(m)).toList();
  }

  Future<BathroomFixture> insert(BathroomFixture fixture) async {
    final now = AppDateUtils.now();
    final id = fixture.id.isEmpty ? UuidUtils.generate() : fixture.id;
    final row = fixture.copyWith(
      id: id,
      createdAt: now,
      updatedAt: now,
    ).toMap();
    await dao.insert(row);
    return BathroomFixture.fromMap(row);
  }

  Future<BathroomFixture> update(BathroomFixture fixture) async {
    final now = AppDateUtils.now();
    final row = fixture.copyWith(updatedAt: now).toMap();
    await dao.update(row);
    return BathroomFixture.fromMap(row);
  }

  Future<void> delete(String id) async {
    await dao.delete(id);
  }
}
