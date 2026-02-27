import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../services/auth_service.dart';
import '../../../../services/repair_service.dart';
import '../../../../models/user_model.dart';
import '../../../../models/repair_request_model.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'new_request_screen.dart';

class DashboardTab extends StatefulWidget {
  const DashboardTab({super.key});

  @override
  State<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab> {
  final AuthService _authService = AuthService();
  final RepairService _repairService = RepairService();
  final User? currentUser = FirebaseAuth.instance.currentUser;

  // Build the Progress Bar for the active repair
  Widget _buildProgressBar(String status) {
    int currentStep = 0;
    if (status == 'assigned') currentStep = 1;
    if (status == 'in-progress') currentStep = 2;
    if (status == 'completed') currentStep = 3;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildStepIcon("Received", LucideIcons.check, currentStep >= 0),
          _buildStepDivider(currentStep >= 1),
          _buildStepIcon("Assigned", LucideIcons.check, currentStep >= 1),
          _buildStepDivider(currentStep >= 2),
          _buildStepIcon("Repairing", LucideIcons.wrench, currentStep >= 2),
          _buildStepDivider(currentStep >= 3),
          _buildStepIcon("Ready", LucideIcons.packageCheck, currentStep >= 3, isEnd: true),
        ],
      ),
    );
  }

  Widget _buildStepDivider(bool isActive) {
    return Expanded(
      child: Container(
        height: 2,
        color: isActive ? Theme.of(context).primaryColor : Colors.grey.withOpacity(0.3),
      ),
    );
  }

  Widget _buildStepIcon(String label, IconData iconData, bool isActive, {bool isEnd = false}) {
    return Column(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: isActive ? Theme.of(context).primaryColor : Colors.grey.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(
            iconData,
            size: 16,
            color: isActive ? Colors.white : Colors.grey,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: isActive ? Theme.of(context).primaryColor : Colors.grey,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (currentUser == null) return const Center(child: Text("Please log in"));

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Header Section (Welcome Back + Name + Notification Bell)
              FutureBuilder<UserModel?>(
                future: _authService.getUserData(currentUser!.uid),
                builder: (context, snapshot) {
                  String name = snapshot.data?.name ?? 'Customer';
                  
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: Colors.orange.shade100,
                            radius: 24,
                            child: const Icon(Icons.person, color: Colors.orange),
                          ),
                          const SizedBox(width: 16),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Welcome back,",
                                style: TextStyle(color: Colors.grey, fontSize: 12),
                              ),
                              Text(
                                name,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.grey.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(LucideIcons.bell, size: 20),
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 32),

              // 2. Main Action Card
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const NewRequestScreen()),
                  );
                },
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Theme.of(context).primaryColor.withOpacity(0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(LucideIcons.wrench, color: Colors.white, size: 32),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        "Start New Repair",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Professional diagnostic in minutes",
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 40),

              // 3. Active Repairs Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "My Active Repairs",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  TextButton(
                    onPressed: () {
                      // Navigate to Requests tab (Optional since they have the bottom nav)
                    },
                    child: Text(
                      "View All",
                      style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold),
                    ),
                  )
                ],
              ),
              const SizedBox(height: 16),

              // Active Repairs Stream
              StreamBuilder<List<RepairRequestModel>>(
                stream: _repairService.getCustomerRequests(currentUser!.uid),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final activeRequests = snapshot.data
                      ?.where((r) => r.status != 'completed')
                      .toList() ?? [];

                  if (activeRequests.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Text(
                          "No active repairs",
                          style: TextStyle(color: Colors.grey.shade400),
                        ),
                      ),
                    );
                  }

                  // Just show the most recent active repair
                  final currentRepair = activeRequests.first;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 24.0),
                    child: Card(
                      elevation: 0,
                      color: Colors.grey.withOpacity(0.05),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                        side: BorderSide(color: Colors.grey.withOpacity(0.1)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 56,
                                  height: 56,
                                  decoration: BoxDecoration(
                                    color: Colors.grey.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: const Icon(LucideIcons.smartphone, size: 28, color: Colors.blueGrey),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            currentRepair.deviceType,
                                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: Theme.of(context).primaryColor.withOpacity(0.1),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              "IN REPAIR",
                                              style: TextStyle(
                                                color: Theme.of(context).primaryColor,
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                                letterSpacing: 0.5,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        "Order #${currentRepair.id.substring(0, 6).toUpperCase()}",
                                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            
                            // The Progress Bar Map
                            _buildProgressBar(currentRepair.status),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              
              // Note: Quick Actions removed as per User Request
            ],
          ),
        ),
      ),
    );
  }
}
