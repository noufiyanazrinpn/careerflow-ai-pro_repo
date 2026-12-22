class JobModel {
  const JobModel({
    required this.id,
    required this.company,
    required this.title,
    required this.location,
    required this.employmentType,
    required this.salary,
    required this.description,
    required this.url,
    required this.status,
    required this.notes,
    this.appliedAt,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String company;
  final String title;
  final String location;
  final String employmentType;
  final String salary;
  final String description;
  final String url;
  final String status;
  final String notes;
  final DateTime? appliedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory JobModel.fromJson(Map<String, dynamic> json) {
    return JobModel(
      id: json['_id']?.toString() ?? '',
      company: json['company']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      location: json['location']?.toString() ?? '',
      employmentType: json['employmentType']?.toString() ?? 'Full-time',
      salary: json['salary']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      url: json['url']?.toString() ?? '',
      status: json['status']?.toString() ?? 'saved',
      notes: json['notes']?.toString() ?? '',
      appliedAt: _parseDate(json['appliedAt']),
      createdAt: _parseDate(json['createdAt']),
      updatedAt: _parseDate(json['updatedAt']),
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }
}
