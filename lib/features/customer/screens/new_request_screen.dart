import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../../../services/repair_service.dart';
import '../../../../models/repair_request_model.dart';

class NewRequestScreen extends StatefulWidget {
  const NewRequestScreen({super.key});

  @override
  State<NewRequestScreen> createState() => _NewRequestScreenState();
}

class _NewRequestScreenState extends State<NewRequestScreen> {
  final _descriptionController = TextEditingController();
  final _deviceController = TextEditingController();
  bool _isLoading = false;

  Future<void> _submitRequest() async {
    if (_descriptionController.text.isEmpty || _deviceController.text.isEmpty) return;

    setState(() => _isLoading = true);
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      final newRequest = RepairRequestModel(
        id: FirebaseFirestore.instance.collection('repair_requests').doc().id,
        customerId: user.uid,
        deviceType: _deviceController.text.trim(),
        issueDescription: _descriptionController.text.trim(),
        status: 'pending',
        createdAt: DateTime.now(),
      );

      await RepairService().createRequest(newRequest);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Request submitted successfully!")),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("New Repair Request")),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  TextField(
                    controller: _deviceController,
                    decoration: const InputDecoration(
                      labelText: "Device Model (e.g. iPhone 13)",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _descriptionController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: "Describe the Issue",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _submitRequest,
                      child: const Text("SUBMIT TO TECHNICIAN"),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}