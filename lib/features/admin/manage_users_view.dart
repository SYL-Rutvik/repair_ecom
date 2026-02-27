import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'add_employee_screen.dart';

class ManageUsersView extends StatelessWidget {
  const ManageUsersView({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: const PreferredSize(
          preferredSize: Size.fromHeight(50.0),
          child: TabBar(
            tabs: [
              Tab(text: "Customers"),
              Tab(text: "Employees"),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _CustomerList(),
            _EmployeeList(),
          ],
        ),
      ),
    );
  }
}

class _CustomerList extends StatelessWidget {
  const _CustomerList();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .where('role', isEqualTo: 'customer')
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final customers = snapshot.data!.docs;
        if (customers.isEmpty) {
          return const Center(child: Text("No customers found."));
        }

        return ListView.builder(
          itemCount: customers.length,
          itemBuilder: (context, index) {
            final customer = customers[index];
            return ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person)),
              title: Text(customer['name'] ?? 'Unknown'),
              subtitle: Text(customer['email'] ?? 'No Email'),
            );
          },
        );
      },
    );
  }
}

class _EmployeeList extends StatelessWidget {
  const _EmployeeList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final employees = snapshot.data!.docs;
          if (employees.isEmpty) {
            return const Center(child: Text("No employees found."));
          }

          return ListView.builder(
            itemCount: employees.length,
            itemBuilder: (context, index) {
              final emp = employees[index];
              return ListTile(
                leading: const CircleAvatar(child: Icon(Icons.engineering)),
                title: Text(emp['name'] ?? 'Unknown'),
                subtitle: Text(emp['email'] ?? 'No Email'),
              );
            },
          );
        },
      ),
    );
  }
}
