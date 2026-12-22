class ResumeAnalysisModel {
  final String id;
  final String jobTitle;
  final int matchScore;
  final String summary;
  final List<String> matchedSkills;
  final List<String> missingSkills;
  final List<String> recommendations;
  final DateTime? createdAt;

  const ResumeAnalysisModel({
    required this.id,
    required this.jobTitle,
    required this.matchScore,
    required this.summary,
    required this.matchedSkills,
    required this.missingSkills,
    required this.recommendations,
    this.createdAt,
  });

  factory ResumeAnalysisModel.fromJson(Map<String, dynamic> json) {
    return ResumeAnalysisModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      jobTitle: json['jobTitle']?.toString() ?? '',
      matchScore: (json['matchScore'] as num?)?.toInt() ?? 0,
      summary: json['summary']?.toString() ?? '',
      matchedSkills: List<String>.from(json['matchedSkills'] ?? []),
      missingSkills: List<String>.from(json['missingSkills'] ?? []),
      recommendations: List<String>.from(json['recommendations'] ?? []),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }
}
