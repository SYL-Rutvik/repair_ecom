import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../services/repair_service.dart';
import '../../../../models/repair_request_model.dart';
import 'package:intl/intl.dart';
import 'customer_request_detail_screen.dart';

class MyRequestsTab extends StatelessWidget {
  const MyRequestsTab({super.key});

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

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final repairService = RepairService();

    return Scaffold(
      appBar: AppBar(title: const Text("My Repairs")),
      body: uid == null
          ? const Center(child: Text("Please log in to view requests."))
          : StreamBuilder<List<RepairRequestModel>>(
              stream: repairService.getCustomerRequests(uid),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                final requests = snapshot.data ?? [];

                if (requests.isEmpty) {
                  return const Center(child: Text("No repair requests found."));
                }

                return ListView.builder(
                  itemCount: requests.length,
                  itemBuilder: (context, index) {
                    final req = requests[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CustomerRequestDetailScreen(request: req),
                            ),
                          );
                        },
                        child: ListTile(
                          leading: const Icon(Icons.build_circle, size: 40, color: Colors.blueGrey),
                          title: Text(req.deviceType),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(req.issueDescription),
                              Text(
                                DateFormat('MMM dd, yyyy').format(req.createdAt),
                                style: const TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                            ],
                          ),
                          trailing: Chip(
                            label: Text(
                              req.status.toUpperCase(),
                              style: const TextStyle(color: Colors.white, fontSize: 10),
                            ),
                            backgroundColor: _getStatusColor(req.status),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
