import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/repair_request_model.dart';
import '../../services/repair_service.dart';
import '../../services/ai_service.dart';
import 'package:lucide_icons/lucide_icons.dart';

class EmployeeJobDetailScreen extends StatefulWidget {
  final RepairRequestModel job;

  const EmployeeJobDetailScreen({super.key, required this.job});

  @override
  State<EmployeeJobDetailScreen> createState() => _EmployeeJobDetailScreenState();
}

class _EmployeeJobDetailScreenState extends State<EmployeeJobDetailScreen> {
  final RepairService _repairService = RepairService();
  final AIService _aiService = AIService();
  late String _currentStatus;
  
  String? _aiSummary;
  bool _isGeneratingSummary = false;

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.job.status;
  }

  String _formatDate(DateTime date) {
    return DateFormat('MMM dd, yyyy - hh:mm a').format(date);
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending': return Colors.orange;
      case 'assigned': return Colors.blue;
      case 'in-progress': return Colors.purple;
      case 'completed': return Colors.green;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Job Details"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Card
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    const Icon(Icons.build_circle, size: 48, color: Colors.blueAccent),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.job.deviceType,
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "ID: ${widget.job.id.substring(0, 8)}...",
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Issue Description Section
            const Text(
              "Issue Description",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.withOpacity(0.3)),
              ),
              child: Text(
                widget.job.issueDescription,
                style: const TextStyle(fontSize: 16),
              ),
            ),
            const SizedBox(height: 12),

            // AI Magic Summary Button
            if (_aiSummary == null && !_isGeneratingSummary)
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton.icon(
                  onPressed: _generateSummary,
                  icon: const Icon(LucideIcons.sparkles, color: Colors.purple),
                  label: const Text(
                    "Magic Summary",
                    style: TextStyle(color: Colors.purple, fontWeight: FontWeight.bold),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.purple, width: 1.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),

             if (_isGeneratingSummary)
               const Center(
                 child: Padding(
                   padding: EdgeInsets.symmetric(vertical: 16.0),
                   child: CircularProgressIndicator(color: Colors.purple),
                 ),
               ),

             if (_aiSummary != null && !_isGeneratingSummary)
              // Summary Display Card
               Container(
                 width: double.infinity,
                 margin: const EdgeInsets.only(top: 8),
                 padding: const EdgeInsets.all(16),
                 decoration: BoxDecoration(
                   color: Colors.purple.withOpacity(0.05),
                   borderRadius: BorderRadius.circular(12),
                   border: Border.all(color: Colors.purple.withOpacity(0.3)),
                 ),
                 child: Column(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: [
                     Row(
                       children: const [
                         Icon(LucideIcons.sparkles, color: Colors.purple, size: 20),
                         SizedBox(width: 8),
                         Text(
                           "AI Summary",
                           style: TextStyle(
                             color: Colors.purple,
                             fontWeight: FontWeight.bold,
                             fontSize: 16,
                           ),
                         ),
                       ],
                     ),
                     const SizedBox(height: 12),
                     // Rendering the response (which contains bullet points from the model)
                     Text(
                       _aiSummary!,
                       style: const TextStyle(fontSize: 15, height: 1.5),
                     ),
                   ],
                 ),
               ),
               
            const SizedBox(height: 24),

            // Status Section
            const Text(
              "Current Status",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Chip(
                  label: Text(
                    _currentStatus.toUpperCase(),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  backgroundColor: _getStatusColor(_currentStatus),
                ),
                const Spacer(),
                ElevatedButton.icon(
                  onPressed: _showUpdateDialog,
                  icon: const Icon(Icons.update),
                  label: const Text("Update Status"),
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            // Meta Info
            const Divider(),
            const SizedBox(height: 8),
             Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Created On:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                  Text(_formatDate(widget.job.createdAt), style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
          ],
        ),
      ),
    );
  }

  void _showUpdateDialog() {
    String newStatus = _currentStatus;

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
                await _repairService.updateRequestStatus(widget.job.id, newStatus);
                setState(() {
                  _currentStatus = newStatus;
                });
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _generateSummary() async {
    setState(() {
      _isGeneratingSummary = true;
    });

    final summary = await _aiService.generateSummary(widget.job.issueDescription);

    if (mounted) {
      setState(() {
        _aiSummary = summary;
        _isGeneratingSummary = false;
      });
    }
  }
}
