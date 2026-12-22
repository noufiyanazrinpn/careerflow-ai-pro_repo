import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/job_model.dart';
import '../dashboard_cubit.dart';
import 'add_application_page.dart';

class ApplicationDetailsPage extends StatelessWidget {
  const ApplicationDetailsPage({
    super.key,
    required this.application,
  });

  final JobModel application;

  Color get _statusColor {
    switch (application.status.toLowerCase()) {
      case 'applied':
        return Colors.blue;
      case 'interview':
        return Colors.orange;
      case 'offer':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return const Color(0xFF7768E8);
    }
  }

  Future<void> _editApplication(BuildContext context) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AddApplicationPage(
          application: application,
        ),
      ),
    );

    if (result == true && context.mounted) {
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _deleteApplication(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete application?'),
        content: Text(
          'Are you sure you want to delete ${application.title} at ${application.company}?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop(false);
            },
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () {
              Navigator.of(dialogContext).pop(true);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    await context.read<DashboardCubit>().deleteApplication(application.id);

    if (!context.mounted) return;

    final state = context.read<DashboardCubit>().state;

    if (state.status == DashboardStatus.failure) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            state.errorMessage ?? 'Could not delete application.',
          ),
        ),
      );
      return;
    }

    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Application Details',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Edit application',
            onPressed: () => _editApplication(context),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete application',
            onPressed: () => _deleteApplication(context),
            icon: const Icon(
              Icons.delete_outline,
              color: Colors.red,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: CircleAvatar(
                radius: 34,
                backgroundColor: const Color(0xFFF0EDFF),
                child: Text(
                  application.company.isEmpty
                      ? '?'
                      : application.company[0].toUpperCase(),
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF7768E8),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                application.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Center(
              child: Text(
                application.company,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: _statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  application.status.toUpperCase(),
                  style: TextStyle(
                    color: _statusColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),
            _sectionTitle('Job Information'),
            _detailTile(
              Icons.location_on_outlined,
              'Location',
              application.location,
            ),
            _detailTile(
              Icons.work_outline,
              'Employment Type',
              application.employmentType,
            ),
            _detailTile(
              Icons.currency_exchange,
              'Salary',
              application.salary,
            ),
            if (application.url.isNotEmpty)
              _detailTile(
                Icons.link,
                'Job URL',
                application.url,
              ),
            const SizedBox(height: 20),
            _sectionTitle('Job Description'),
            _contentCard(application.description),
            const SizedBox(height: 20),
            _sectionTitle('Personal Notes'),
            _contentCard(application.notes),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _detailTile(
    IconData icon,
    String label,
    String value,
  ) {
    if (value.isEmpty) return const SizedBox.shrink();

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        icon,
        color: const Color(0xFF7768E8),
      ),
      title: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          color: Colors.grey,
        ),
      ),
      subtitle: Text(
        value,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _contentCard(String content) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          content.isEmpty ? 'No information added.' : content,
          style: const TextStyle(
            fontSize: 14,
            height: 1.6,
          ),
        ),
      ),
    );
  }
}
