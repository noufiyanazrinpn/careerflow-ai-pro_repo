import 'package:careerflow_mobile/features/dashboard/data/models/job_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../dashboard_cubit.dart';

class AddApplicationPage extends StatefulWidget {
  const AddApplicationPage({
    super.key,
    this.application,
  });

  final JobModel? application;

  bool get isEditing => application != null;

  @override
  State<AddApplicationPage> createState() => _AddApplicationPageState();
}

class _AddApplicationPageState extends State<AddApplicationPage> {
  final _formKey = GlobalKey<FormState>();

  final _companyController = TextEditingController();
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _salaryController = TextEditingController();
  final _urlController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _notesController = TextEditingController();

  String _employmentType = 'Full-time';
  String _status = 'saved';
  bool _isSubmitting = false;

  final List<String> _employmentTypes = [
    'Full-time',
    'Part-time',
    'Contract',
    'Internship',
    'Freelance',
    'Remote',
  ];

  final Map<String, String> _statuses = {
    'saved': 'Saved',
    'applied': 'Applied',
    'interview': 'Interview',
    'offer': 'Offer',
    'rejected': 'Rejected',
  };

  @override
  void initState() {
    super.initState();

    final application = widget.application;

    if (application != null) {
      _companyController.text = application.company;
      _titleController.text = application.title;
      _locationController.text = application.location;
      _salaryController.text = application.salary;
      _urlController.text = application.url;
      _descriptionController.text = application.description;
      _notesController.text = application.notes;

      _employmentType = _employmentTypes.contains(application.employmentType)
          ? application.employmentType
          : 'Full-time';

      _status = _statuses.containsKey(application.status)
          ? application.status
          : 'saved';
    }
  }

  @override
  void dispose() {
    _companyController.dispose();
    _titleController.dispose();
    _locationController.dispose();
    _salaryController.dispose();
    _urlController.dispose();
    _descriptionController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String? _validateRequired(String? value, String field) {
    if (value == null || value.trim().isEmpty) {
      return '$field is required';
    }
    return null;
  }

  Future<void> _submitApplication() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final cubit = context.read<DashboardCubit>();
      final application = widget.application;

      if (widget.isEditing && application != null) {
        await cubit.updateApplication(
          id: application.id,
          company: _companyController.text,
          title: _titleController.text,
          location: _locationController.text,
          employmentType: _employmentType,
          salary: _salaryController.text,
          description: _descriptionController.text,
          url: _urlController.text,
          status: _status,
          notes: _notesController.text,
        );
      } else {
        await cubit.createApplication(
          company: _companyController.text,
          title: _titleController.text,
          location: _locationController.text,
          employmentType: _employmentType,
          salary: _salaryController.text,
          description: _descriptionController.text,
          url: _urlController.text,
          status: _status,
          notes: _notesController.text,
        );
      }

      if (!mounted) return;

      final dashboardState = cubit.state;

      if (dashboardState.status == DashboardStatus.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.isEditing
                  ? 'Application updated successfully!'
                  : 'Application added successfully!',
            ),
          ),
        );

        Navigator.of(context).pop(true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              dashboardState.errorMessage ?? 'Unable to save application.',
            ),
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xFF7768E8);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isEditing ? 'Edit Application' : 'Add Application',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'JOB DETAILS',
              style: TextStyle(
                color: purple,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _companyController,
              label: 'Company name',
              hint: 'e.g. Google',
              validator: (value) => _validateRequired(value, 'Company name'),
              maxLength: 120,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _titleController,
              label: 'Job title',
              hint: 'e.g. Flutter Developer',
              validator: (value) => _validateRequired(value, 'Job title'),
              maxLength: 120,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _locationController,
              label: 'Location',
              hint: 'e.g. Dubai, UAE',
              maxLength: 120,
            ),
            const SizedBox(height: 16),
            _buildDropdown(
              label: 'Employment type',
              value: _employmentType,
              items: _employmentTypes,
              onChanged: (value) {
                if (value != null) {
                  setState(() => _employmentType = value);
                }
              },
            ),
            const SizedBox(height: 24),
            const Text(
              'APPLICATION DETAILS',
              style: TextStyle(
                color: purple,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _salaryController,
              label: 'Salary',
              hint: 'e.g. AED 8,000 - 10,000',
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _urlController,
              label: 'Job posting URL',
              hint: 'https://example.com/job',
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return null;
                }

                final uri = Uri.tryParse(value.trim());

                if (uri == null ||
                    !uri.hasScheme ||
                    !['http', 'https'].contains(uri.scheme) ||
                    uri.host.isEmpty) {
                  return 'Enter a valid HTTP or HTTPS URL';
                }

                return null;
              },
            ),
            const SizedBox(height: 16),
            _buildDropdown(
              label: 'Application status',
              value: _status,
              items: _statuses.keys.toList(),
              displayValues: _statuses,
              onChanged: (value) {
                if (value != null) {
                  setState(() => _status = value);
                }
              },
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _descriptionController,
              label: 'Job description',
              hint: 'Add the job description...',
              maxLines: 5,
              maxLength: 20000,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _notesController,
              label: 'Notes',
              hint: 'Add your personal notes...',
              maxLines: 3,
              maxLength: 5000,
            ),
            const SizedBox(height: 28),
            SizedBox(
              height: 52,
              child: FilledButton.icon(
                onPressed: _isSubmitting ? null : _submitApplication,
                icon: _isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(widget.isEditing ? Icons.save_outlined : Icons.add),
                label: Text(
                  _isSubmitting
                      ? (widget.isEditing
                          ? 'Updating application...'
                          : 'Saving application...')
                      : (widget.isEditing
                          ? 'Update application'
                          : 'Save application'),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    String? Function(String?)? validator,
    int maxLines = 1,
    int? maxLength,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      maxLines: maxLines,
      maxLength: maxLength,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    Map<String, String>? displayValues,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      items: items.map((item) {
        return DropdownMenuItem<String>(
          value: item,
          child: Text(displayValues?[item] ?? item),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }
}
