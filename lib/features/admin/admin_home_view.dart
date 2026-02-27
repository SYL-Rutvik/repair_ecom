import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AdminHomeView extends StatelessWidget {
  const AdminHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      // Listen for requests that are submitted but not yet assigned
      stream: FirebaseFirestore.instance
          .collection('service_requests')
          .where('status', isEqualTo: 'submitted')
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
              elevation: 2,
              margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Colors.blueAccent,
                  child: Icon(Icons.build, color: Colors.white),
                ),
                title: Text(data['issue_description'] ?? "New Request"),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Customer: ${data['customer_name'] ?? 'Unknown'}"),
                    Text(
                      "Date: ${data['createdAt'] != null ? (data['createdAt'] as Timestamp).toDate().toString().split(' ')[0] : 'N/A'}",
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
                trailing: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  onPressed: () => _showAssignSheet(context, req.id),
                  child: const Text(
                    "Assign",
                    style: TextStyle(color: Colors.white),
                  ),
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
                              // Update the request in Firestore
                              await FirebaseFirestore.instance
                                  .collection('service_requests')
                                  .doc(requestId)
                                  .update({
                                    'status': 'assigned',
                                    'assigned_to': emp.id,
                                    'assigned_name': emp['name'],
                                    'assigned_at': FieldValue.serverTimestamp(),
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
