import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/models/resume_analysis_model.dart';
import '../data/resume_repository.dart';

enum ResumeStatus {
  initial,
  uploading,
  analyzing,
  success,
  failure,
}

class ResumeState extends Equatable {
  final ResumeStatus status;
  final PlatformFile? selectedFile;
  final ResumeAnalysisModel? analysis;
  final List<ResumeAnalysisModel> history;
  final String? errorMessage;
  final String? resumeText;

  const ResumeState({
    this.status = ResumeStatus.initial,
    this.selectedFile,
    this.analysis,
    this.history = const [],
    this.errorMessage,
    this.resumeText,
  });

  @override
  List<Object?> get props => [
        status,
        selectedFile,
        analysis,
        history,
        errorMessage,
        resumeText,
      ];
}

class ResumeCubit extends Cubit<ResumeState> {
  final ResumeRepository _repository;

  ResumeCubit(this._repository) : super(const ResumeState());

  void selectFile(PlatformFile file) {
    emit(
      ResumeState(
        selectedFile: file,
        history: state.history,
      ),
    );
  }

  Future<void> analyzeResume({
    required String jobTitle,
    required String jobDescription,
  }) async {
    final file = state.selectedFile;

    if (file == null) {
      emit(
        ResumeState(
          status: ResumeStatus.failure,
          errorMessage: 'Please select a PDF resume first.',
          history: state.history,
        ),
      );
      return;
    }

    try {
      emit(
        ResumeState(
          status: ResumeStatus.uploading,
          selectedFile: file,
          history: state.history,
        ),
      );

      final resumeText = await _repository.uploadResume(file);

      emit(
        ResumeState(
          status: ResumeStatus.analyzing,
          selectedFile: file,
          resumeText: resumeText,
          history: state.history,
        ),
      );

      final result = await _repository.analyzeResume(
        resumeText: resumeText,
        jobDescription: jobDescription,
        jobTitle: jobTitle,
      );

      emit(
        ResumeState(
          status: ResumeStatus.success,
          selectedFile: file,
          analysis: result,
          resumeText: resumeText,
          history: state.history,
        ),
      );

      await loadHistory();
    } catch (error) {
      emit(
        ResumeState(
          status: ResumeStatus.failure,
          selectedFile: file,
          resumeText: state.resumeText,
          history: state.history,
          errorMessage: error.toString().replaceFirst('Exception: ', ''),
        ),
      );
    }
  }

  Future<void> loadHistory() async {
    try {
      final history = await _repository.getAnalyses();

      emit(
        ResumeState(
          status: state.status,
          selectedFile: state.selectedFile,
          analysis: state.analysis,
          resumeText: state.resumeText,
          history: history,
          errorMessage: state.errorMessage,
        ),
      );
    } catch (_) {
      // Keep the current analysis even if history cannot be loaded.
    }
  }

  void reset() {
    emit(const ResumeState());
  }
}
