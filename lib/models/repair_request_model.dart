import 'package:cloud_firestore/cloud_firestore.dart';

class RepairRequestModel {
  final String id;
  final String customerId;
  final String deviceType;
  final String issueDescription;
  final String status; // 'pending', 'assigned', 'in-progress', 'completed'
  final String? assignedEmployeeId;
  final DateTime createdAt;

  RepairRequestModel({
    required this.id,
    required this.customerId,
    required this.deviceType,
    required this.issueDescription,
    required this.status,
    this.assignedEmployeeId,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'customerId': customerId,
      'deviceType': deviceType,
      'issueDescription': issueDescription,
      'status': status,
      'assignedEmployeeId': assignedEmployeeId,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory RepairRequestModel.fromMap(Map<String, dynamic> map, String id) {
    return RepairRequestModel(
      id: id,
      customerId: map['customerId'] ?? '',
      deviceType: map['deviceType'] ?? '',
      issueDescription: map['issueDescription'] ?? '',
      status: map['status'] ?? 'pending',
      assignedEmployeeId: map['assignedEmployeeId'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
