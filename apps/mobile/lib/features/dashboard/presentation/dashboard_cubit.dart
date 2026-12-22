import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/dashboard_repository.dart';
import '../data/models/job_model.dart';

enum DashboardStatus {
  initial,
  loading,
  success,
  failure,
}

class DashboardState extends Equatable {
  const DashboardState({
    this.status = DashboardStatus.initial,
    this.applications = 0,
    this.interviews = 0,
    this.offers = 0,
    this.saved = 0,
    this.items = const [],
    this.errorMessage,
  });

  final DashboardStatus status;
  final int applications;
  final int interviews;
  final int offers;
  final int saved;
  final List<JobModel> items;
  final String? errorMessage;

  @override
  List<Object?> get props => [
        status,
        applications,
        interviews,
        offers,
        saved,
        items,
        errorMessage,
      ];
}

class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit(this._repository) : super(const DashboardState());

  final DashboardRepository _repository;

  Future<void> createApplication({
    required String company,
    required String title,
    String location = '',
    String employmentType = 'Full-time',
    String salary = '',
    String description = '',
    String url = '',
    String status = 'saved',
    String notes = '',
  }) async {
    try {
      await _repository.createJob(
        company: company,
        title: title,
        location: location,
        employmentType: employmentType,
        salary: salary,
        description: description,
        url: url,
        status: status,
        notes: notes,
      );

      await load();
    } catch (error) {
      emit(
        DashboardState(
          status: DashboardStatus.failure,
          errorMessage: error.toString().replaceFirst('Exception: ', ''),
        ),
      );
    }
  }

  Future<void> updateApplication({
    required String id,
    required String company,
    required String title,
    String location = '',
    String employmentType = 'Full-time',
    String salary = '',
    String description = '',
    String url = '',
    String status = 'saved',
    String notes = '',
  }) async {
    try {
      await _repository.updateJob(
        id: id,
        company: company,
        title: title,
        location: location,
        employmentType: employmentType,
        salary: salary,
        description: description,
        url: url,
        status: status,
        notes: notes,
      );

      await load();
    } catch (error) {
      emit(
        DashboardState(
          status: DashboardStatus.failure,
          errorMessage: error.toString().replaceFirst('Exception: ', ''),
        ),
      );
    }
  }

  Future<void> deleteApplication(String id) async {
    try {
      await _repository.deleteJob(id);
      await load();
    } catch (error) {
      emit(
        DashboardState(
          status: DashboardStatus.failure,
          applications: state.applications,
          interviews: state.interviews,
          offers: state.offers,
          saved: state.saved,
          items: state.items,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> load() async {
    emit(const DashboardState(status: DashboardStatus.loading));

    try {
      final results = await Future.wait<Object>([
        _repository.getJobs(),
        _repository.getAnalytics(),
      ]);

      final jobs = results[0] as List<JobModel>;
      final analytics = results[1] as Map<String, dynamic>;

      final savedCount = jobs.where((job) => job.status == 'saved').length;

      emit(
        DashboardState(
          status: DashboardStatus.success,
          applications: _toInt(analytics['total']),
          interviews: _toInt(analytics['interviews']),
          offers: _toInt(analytics['offers']),
          saved: savedCount,
          items: jobs.take(5).toList(),
        ),
      );
    } catch (error) {
      emit(
        DashboardState(
          status: DashboardStatus.failure,
          errorMessage: error.toString().replaceFirst('Exception: ', ''),
        ),
      );
    }
  }

  int _toInt(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
