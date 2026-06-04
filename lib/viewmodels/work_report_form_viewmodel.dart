import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/work_report.dart';
import '../../data/repository/work_report_repository.dart';
import 'providers/repository_providers.dart';

class WorkReportFormViewModel extends StateNotifier<WorkReport> {
  final WorkReportRepository _workReportRepository;

  WorkReportFormViewModel(
    this._workReportRepository, {
    WorkReport? report,
    String? projectId,
  }) : super(report ?? WorkReport.empty(projectId: projectId));

  void updateField(String field, dynamic value) {
    final current = state;
    switch (field) {
      case 'projectId':
        state = current.copyWith(projectId: value);
        break;
      case 'workerId':
        state = current.copyWith(workerId: value);
        break;
      case 'date':
        state = current.copyWith(date: value);
        break;
      case 'hoursWorked':
        state = current.copyWith(hoursWorked: value);
        break;
      case 'description':
        state = current.copyWith(description: value);
        break;
      case 'period':
        state = current.copyWith(period: value);
        break;
    }
  }

  Future<void> save() async {
    try {
      if (state.id.isEmpty) {
        await _workReportRepository.insert(state);
      } else {
        await _workReportRepository.update(state);
      }
    } catch (error, stackTrace) {
      throw error;
    }
  }
}

final workReportFormViewModelProvider =
    StateNotifierProvider<WorkReportFormViewModel, WorkReport>(
  (ref) {
    final workReportRepository = ref.watch(workReportRepositoryProvider);
    return WorkReportFormViewModel(workReportRepository);
  },
);
