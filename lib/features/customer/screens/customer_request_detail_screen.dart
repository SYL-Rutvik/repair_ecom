import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../models/repair_request_model.dart';
import 'package:lucide_icons/lucide_icons.dart';

class CustomerRequestDetailScreen extends StatelessWidget {
  final RepairRequestModel request;

  const CustomerRequestDetailScreen({super.key, required this.request});

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending': return Colors.orange;
      case 'assigned': return Colors.blue;
      case 'in-progress': return Colors.purple;
      case 'completed': return Colors.green;
      default: return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'pending': return LucideIcons.clock;
      case 'assigned': return LucideIcons.userCheck;
      case 'in-progress': return LucideIcons.settings;
      case 'completed': return LucideIcons.checkCircle;
      default: return LucideIcons.helpCircle;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Request Details"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: _getStatusColor(request.status).withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _getStatusColor(request.status).withOpacity(0.5)),
              ),
              child: Column(
                children: [
                  Icon(
                    _getStatusIcon(request.status),
                    size: 64,
                    color: _getStatusColor(request.status),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Status: ${request.status.toUpperCase()}",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: _getStatusColor(request.status),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Submitted on ${DateFormat('MMM dd, yyyy').format(request.createdAt)}",
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Device Information
            const Text(
              "Device Information",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 0,
              color: Theme.of(context).cardColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey.withOpacity(0.2)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    const Icon(LucideIcons.smartphone, size: 32, color: Colors.blueAccent),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Device Type", style: TextStyle(color: Colors.grey, fontSize: 12)),
                        Text(request.deviceType, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Issue Description
            const Text(
              "Reported Issue",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 0,
              color: Theme.of(context).cardColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey.withOpacity(0.2)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: SizedBox(
                  width: double.infinity,
                  child: Text(
                    request.issueDescription,
                    style: const TextStyle(fontSize: 16, height: 1.5),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
