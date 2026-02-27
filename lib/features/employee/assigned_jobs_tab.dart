import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/repair_service.dart';
import '../../models/repair_request_model.dart';
import 'package:intl/intl.dart';

class AssignedJobsTab extends StatefulWidget {
  const AssignedJobsTab({super.key});

  @override
  State<AssignedJobsTab> createState() => _AssignedJobsTabState();
}

class _AssignedJobsTabState extends State<AssignedJobsTab> {
  final RepairService _repairService = RepairService();
  final String _currentEmployeeId = FirebaseAuth.instance.currentUser?.uid ?? '';

  String _formatDate(DateTime date) {
    return DateFormat('MMM dd, yyyy - hh:mm a').format(date);
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'assigned':
        return Colors.blue;
      case 'in-progress':
        return Colors.purple;
      case 'completed':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  void _showUpdateDialog(RepairRequestModel request) {
    String newStatus = request.status;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Update Job Status'),
          content: DropdownButtonFormField<String>(
            value: newStatus,
            decoration: const InputDecoration(labelText: 'Status'),
            items: const [
              DropdownMenuItem(value: 'assigned', child: Text('Assigned')),
              DropdownMenuItem(value: 'in-progress', child: Text('In Progress')),
              DropdownMenuItem(value: 'completed', child: Text('Completed')),
            ],
            onChanged: (val) {
              if (val != null) setState(() => newStatus = val);
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                await _repairService.updateRequestStatus(request.id, newStatus);
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Update'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_currentEmployeeId.isEmpty) {
      return const Center(child: Text("Error: Not logged in"));
    }

    return StreamBuilder<List<RepairRequestModel>>(
      stream: _repairService.getAssignedJobs(_currentEmployeeId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final jobs = snapshot.data ?? [];

        if (jobs.isEmpty) {
          return const Center(child: Text('No assigned jobs currently.'));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: jobs.length,
          itemBuilder: (context, index) {
            final job = jobs[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              child: ListTile(
                title: Text('${job.deviceType} Repair'),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    Text('Issue: ${job.issueDescription}'),
                    const SizedBox(height: 4),
                    Text('Created: ${_formatDate(job.createdAt)}', style: const TextStyle(fontSize: 12)),
                  ],
                ),
                trailing: TextButton(
                  onPressed: () => _showUpdateDialog(job),
                  style: TextButton.styleFrom(
                    foregroundColor: _getStatusColor(job.status),
                  ),
                  child: Text(job.status.toUpperCase()),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
