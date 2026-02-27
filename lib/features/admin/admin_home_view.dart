import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../services/ai_service.dart';
import 'package:lucide_icons/lucide_icons.dart';

class AdminHomeView extends StatelessWidget {
  const AdminHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      // Listen for all repair requests (the correct collection)
      stream: FirebaseFirestore.instance
          .collection('repair_requests')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.inbox, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text("No pending service requests"),
              ],
            ),
          );
        }

        final requests = snapshot.data!.docs;

        return ListView.builder(
          itemCount: requests.length,
          padding: const EdgeInsets.all(8),
          itemBuilder: (context, index) {
            final req = requests[index];
            final data = req.data() as Map<String, dynamic>;

            return Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Colors.grey.withOpacity(0.2)),
              ),
              margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.build, color: Theme.of(context).primaryColor),
                ),
                title: Text(
                  data['issueDescription'] ?? "New Request",
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Device: ${data['deviceType'] ?? 'Unknown'}"),
                      const SizedBox(height: 4),
                      Text(
                        "Date: ${data['createdAt'] != null ? (data['createdAt'] as Timestamp).toDate().toString().split(' ')[0] : 'N/A'}",
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                        if (data['status'] == 'assigned' || data['status'] == 'in-progress')
                          Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.blue.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                "Assigned to: ${data['assigned_name'] ?? 'Employee'}",
                                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blueAccent, fontSize: 12),
                              ),
                            ),
                          ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: () {
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                              ),
                              builder: (context) {
                                return Padding(
                                  padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
                                  child: _AIEstimateSheet(
                                    deviceType: data['deviceType'] ?? 'Unknown',
                                    issueDescription: data['issueDescription'] ?? 'No description provided.',
                                  ),
                                );
                              },
                            );
                          },
                          icon: const Icon(LucideIcons.sparkles, color: Colors.purple, size: 16),
                          label: const Text(
                            "Get AI Estimate",
                            style: TextStyle(color: Colors.purple, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: Colors.purple.withOpacity(0.5), width: 1),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            minimumSize: const Size(0, 32),
                          ),
                        ),
                    ],
                  ),
                ),
                trailing: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: data['status'] == 'pending' ? Colors.green : Colors.orange,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: Icon(data['status'] == 'pending' ? Icons.assignment_ind : Icons.swap_horiz, size: 16),
                  label: Text(data['status'] == 'pending' ? "Assign" : "Reassign"),
                  onPressed: () => _showAssignSheet(context, req.id),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // Logic to show available employees and assign the task
  void _showAssignSheet(BuildContext context, String requestId) async {
    final employeesSnapshot = await FirebaseFirestore.instance
        .collection('users')
        .where('role', isEqualTo: 'employee')
        .get();

    if (!context.mounted) return;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          height: 400,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Assign Technician",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const Divider(),
              Expanded(
                child: employeesSnapshot.docs.isEmpty
                    ? const Center(
                        child: Text(
                          "No employees found. Please add one first.",
                        ),
                      )
                    : ListView.builder(
                        itemCount: employeesSnapshot.docs.length,
                        itemBuilder: (context, index) {
                          final emp = employeesSnapshot.docs[index];
                          return ListTile(
                            leading: const CircleAvatar(
                              child: Icon(Icons.person),
                            ),
                            title: Text(emp['name']),
                            subtitle: Text(emp['email']),
                            onTap: () async {
                                // Update the request in Firestore with the correct fields
                                await FirebaseFirestore.instance
                                    .collection('repair_requests')
                                    .doc(requestId)
                                    .update({
                                      'status': 'assigned',
                                      'assignedEmployeeId': emp.id,
                                      'assigned_name': emp['name'], // Storing name for quick UI access
                                    });
                              if (context.mounted) Navigator.pop(context);
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AIEstimateSheet extends StatefulWidget {
  final String deviceType;
  final String issueDescription;

  const _AIEstimateSheet({required this.deviceType, required this.issueDescription});

  @override
  State<_AIEstimateSheet> createState() => _AIEstimateSheetState();
}

class _AIEstimateSheetState extends State<_AIEstimateSheet> {
  final AIService _aiService = AIService();
  bool _isLoading = true;
  String? _estimate;

  @override
  void initState() {
    super.initState();
    _fetchEstimate();
  }

  Future<void> _fetchEstimate() async {
    final result = await _aiService.generatePriceEstimate(
      widget.deviceType,
      widget.issueDescription,
    );
    if (mounted) {
      setState(() {
        _estimate = result;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: const [
              Icon(LucideIcons.sparkles, color: Colors.purple),
              SizedBox(width: 8),
              Text(
                "Smart Price Estimator",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.purple),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32.0),
                child: CircularProgressIndicator(color: Colors.purple),
              ),
            )
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.purple.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.purple.withOpacity(0.2)),
              ),
              child: Text(
                _estimate ?? 'Failed to generate estimate.',
                style: const TextStyle(fontSize: 15, height: 1.5),
              ),
            ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              onPressed: () => Navigator.pop(context),
              child: const Text("Close", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }
}
