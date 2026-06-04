import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/work_report.dart';
import '../../data/repository/work_report_repository.dart';
import 'providers/repository_providers.dart';

class WorkReportListViewModel
    extends StateNotifier<AsyncValue<List<WorkReport>>> {
  final WorkReportRepository _workReportRepository;
  String? _projectIdFilter;

  WorkReportListViewModel(this._workReportRepository, {String? projectId})
      : _projectIdFilter = projectId,
        super(const AsyncValue.loading()) {
    loadReports();
  }

  Future<void> loadReports() async {
    state = const AsyncValue.loading();
    try {
      List<WorkReport> reports;
      if (_projectIdFilter != null) {
        reports =
            await _workReportRepository.getByProject(_projectIdFilter!);
      } else {
        reports = await _workReportRepository.getAll();
      }
      state = AsyncValue.data(reports);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  void filterByProject(String? id) {
    _projectIdFilter = id;
    loadReports();
  }

  void filterByPeriod(String period) {
    final currentState = state;
    currentState.whenData((reports) {
      final filtered = reports
          .where((r) => r.period == period)
          .toList();
      state = AsyncValue.data(filtered);
    });
  }

  Future<void> deleteReport(String id) async {
    try {
      await _workReportRepository.delete(id);
      loadReports();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
}

final workReportListViewModelProvider = StateNotifierProvider<
    WorkReportListViewModel, AsyncValue<List<WorkReport>>>(
  (ref) {
    final workReportRepository = ref.watch(workReportRepositoryProvider);
    return WorkReportListViewModel(workReportRepository);
  },
);
