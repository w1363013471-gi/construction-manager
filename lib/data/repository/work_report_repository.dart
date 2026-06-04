import '../../models/work_report.dart';
import '../../core/utils/uuid_utils.dart';
import '../../core/utils/date_utils.dart';
import '../dao/work_report_dao.dart';

class WorkReportRepository {
  final WorkReportDao _dao;

  WorkReportRepository(this._dao);

  Future<List<WorkReport>> getAll() async {
    final maps = await _dao.getAll();
    return maps.map((m) => WorkReport.fromMap(m)).toList();
  }

  Future<WorkReport?> getById(String id) async {
    final map = await _dao.getById(id);
    return map != null ? WorkReport.fromMap(map) : null;
  }

  Future<List<WorkReport>> getByProjectId(String projectId) async {
    final maps = await _dao.getByProjectId(projectId);
    return maps.map((m) => WorkReport.fromMap(m)).toList();
  }

  Future<List<WorkReport>> getByWorkerId(String workerId) async {
    final maps = await _dao.getByWorkerId(workerId);
    return maps.map((m) => WorkReport.fromMap(m)).toList();
  }

  Future<List<WorkReport>> getByDateRange(String start, String end) async {
    final maps = await _dao.getByDateRange(start, end);
    return maps.map((m) => WorkReport.fromMap(m)).toList();
  }

  Future<List<WorkReport>> getByMonth(String yearMonth) async {
    final maps = await _dao.getByMonth(yearMonth);
    return maps.map((m) => WorkReport.fromMap(m)).toList();
  }

  Future<WorkReport> insert(WorkReport report) async {
    final id = report.id.isEmpty ? UuidUtils.generate() : report.id;
    final now = AppDateUtils.now();

    final toInsert = report.copyWith(
      id: id,
      createdAt: report.createdAt.isEmpty ? now : report.createdAt,
      updatedAt: now,
    );

    await _dao.insert(toInsert.toMap());
    return toInsert;
  }

  Future<WorkReport> update(WorkReport report) async {
    final toUpdate = report.copyWith(updatedAt: AppDateUtils.now());
    await _dao.update(toUpdate.toMap());
    return toUpdate;
  }

  Future<void> delete(String id) async {
    await _dao.delete(id);
  }
}
