import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'add_employee_screen.dart';

class ManageEmployeesView extends StatelessWidget {
  const ManageEmployeesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Floating button to open the "Add Employee" form
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const AddEmployeeScreen()),
        ),
        label: const Text("Add Staff"),
        icon: const Icon(Icons.add),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .where('role', isEqualTo: 'employee')
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());

          final employees = snapshot.data!.docs;
          if (employees.isEmpty)
            return const Center(child: Text("No employees found."));

          return ListView.builder(
            itemCount: employees.length,
            itemBuilder: (context, index) {
              final emp = employees[index];
              return ListTile(
                leading: const CircleAvatar(child: Icon(Icons.engineering)),
                title: Text(emp['name']),
                subtitle: Text(emp['email']),
                trailing: const Icon(Icons.chevron_right),
              );
            },
          );
        },
      ),
    );
  }
}
