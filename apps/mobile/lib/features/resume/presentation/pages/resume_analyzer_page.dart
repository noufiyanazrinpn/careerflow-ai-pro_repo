import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../resume_cubit.dart';

class ResumeAnalyzerPage extends StatefulWidget {
  const ResumeAnalyzerPage({super.key});

  @override
  State<ResumeAnalyzerPage> createState() => _ResumeAnalyzerPageState();
}

class _ResumeAnalyzerPageState extends State<ResumeAnalyzerPage> {
  final _formKey = GlobalKey<FormState>();
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _resultsKey = GlobalKey();
  final _jobTitleController = TextEditingController();
  final _jobDescriptionController = TextEditingController();

  Widget _buildResultCard({
    required String title,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEDF0F5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildSkillList(List<String> skills, Color color) {
    if (skills.isEmpty) {
      return const Text('No items to display.');
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: skills.map((skill) {
        return Chip(
          avatar: Icon(
            Icons.circle,
            color: color,
            size: 10,
          ),
          label: Text(skill),
          backgroundColor: color.withValues(alpha: 0.08),
          side: BorderSide.none,
        );
      }).toList(),
    );
  }

  Future<void> _pickResume() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      withData: true,
      allowMultiple: false,
    );

    if (!mounted || result == null || result.files.isEmpty) return;

    context.read<ResumeCubit>().selectFile(result.files.first);
  }

  void _analyzeResume() {
    if (!_formKey.currentState!.validate()) return;

    context.read<ResumeCubit>().analyzeResume(
          jobTitle: _jobTitleController.text.trim(),
          jobDescription: _jobDescriptionController.text.trim(),
        );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _jobTitleController.dispose();
    _jobDescriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = context.read<ResumeCubit>().state;

      if (state.status == ResumeStatus.success &&
          state.analysis != null &&
          _scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOut,
        );
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Resume Analyzer'),
      ),
      body: BlocConsumer<ResumeCubit, ResumeState>(
        listener: (context, state) {
          if (state.status == ResumeStatus.success && state.analysis != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              final resultsContext = _resultsKey.currentContext;

              if (resultsContext != null) {
                Scrollable.ensureVisible(
                  resultsContext,
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.easeOut,
                  alignment: 0.05,
                );
              }
            });
          }
        },
        builder: (context, state) {
          final isLoading = state.status == ResumeStatus.uploading ||
              state.status == ResumeStatus.analyzing;

          return SingleChildScrollView(
            controller: _scrollController,
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Make your resume stand out.',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Upload your resume and compare it with a job description to discover how well they match.',
                    style: TextStyle(
                      color: Colors.black54,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Resume upload
                  const Text(
                    'Your resume',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 10),
                  InkWell(
                    onTap: isLoading ? null : _pickResume,
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1EFFF),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: const Color(0xFFD8D0FF),
                        ),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.picture_as_pdf_outlined,
                            size: 38,
                            color: Color(0xFF7768E8),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            state.selectedFile?.name ??
                                'Tap to upload your PDF resume',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 5),
                          const Text(
                            'PDF only · Maximum 5 MB',
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Job title
                  const Text(
                    'Job title',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _jobTitleController,
                    maxLength: 120,
                    decoration: InputDecoration(
                      hintText: 'e.g. Full Stack Developer',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter the job title.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Job description
                  const Text(
                    'Job description',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _jobDescriptionController,
                    maxLength: 12000,
                    maxLines: 7,
                    decoration: InputDecoration(
                      hintText: 'Paste the job description here...',
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().length < 40) {
                        return 'Please enter at least 40 characters.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  // Error message
                  if (state.status == ResumeStatus.failure &&
                      state.errorMessage != null) ...[
                    Text(
                      state.errorMessage!,
                      style: const TextStyle(color: Colors.red),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Analyze button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: isLoading ? null : _analyzeResume,
                      icon: isLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.auto_awesome),
                      label: Text(
                        state.status == ResumeStatus.uploading
                            ? 'Uploading resume...'
                            : state.status == ResumeStatus.analyzing
                                ? 'Analyzing resume...'
                                : 'Analyze Resume',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7768E8),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),

                  if (state.status == ResumeStatus.success &&
                      state.analysis != null) ...[
                    const SizedBox(height: 32),
                    const Divider(),
                    const SizedBox(height: 20),

                    Text(
                      'Your Resume Analysis',
                      key: _resultsKey,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Match score
                    Center(
                      child: Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFF1EFFF),
                          border: Border.all(
                            color: const Color(0xFF7768E8),
                            width: 7,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '${state.analysis!.matchScore}%',
                              style: const TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF7768E8),
                              ),
                            ),
                            const Text(
                              'Match Score',
                              style: TextStyle(color: Colors.black54),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Summary
                    _buildResultCard(
                      title: 'AI Summary',
                      child: Text(
                        state.analysis!.summary,
                        style: const TextStyle(height: 1.5),
                      ),
                    ),

                    // Matched skills
                    _buildResultCard(
                      title: 'Matched Skills',
                      child: _buildSkillList(
                        state.analysis!.matchedSkills,
                        Colors.green,
                      ),
                    ),

                    // Missing skills
                    _buildResultCard(
                      title: 'Skills to Improve',
                      child: _buildSkillList(
                        state.analysis!.missingSkills,
                        Colors.orange,
                      ),
                    ),

                    // Recommendations
                    _buildResultCard(
                      title: 'Recommendations',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: state.analysis!.recommendations
                            .asMap()
                            .entries
                            .map(
                              (entry) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(
                                      Icons.check_circle_outline,
                                      color: Color(0xFF7768E8),
                                      size: 20,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        entry.value,
                                        style: const TextStyle(height: 1.4),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
