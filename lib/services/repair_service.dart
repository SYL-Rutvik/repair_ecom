import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/repair_request_model.dart';

class RepairService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // CUSTOMER: Create a new repair request
  Future<void> createRequest(RepairRequestModel request) async {
    try {
      await _db.collection('repair_requests').doc(request.id).set(request.toMap());
    } catch (e) {
      rethrow;
    }
  }

  // CUSTOMER: View their own requests
  Stream<List<RepairRequestModel>> getCustomerRequests(String customerId) {
    return _db
        .collection('repair_requests')
        .where('customerId', isEqualTo: customerId)
        // Removed .orderBy to prevent needing a composite index
        .snapshots()
        .map((snapshot) {
          final list = snapshot.docs
              .map((doc) => RepairRequestModel.fromMap(doc.data(), doc.id))
              .toList();
          // Sort locally in Dart (descending by date)
          list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return list;
        });
  }

  // ADMIN/EMPLOYEE: View all requests
  Stream<List<RepairRequestModel>> getAllRequests() {
    return _db
        .collection('repair_requests')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => RepairRequestModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // EMPLOYEE: View jobs assigned to them
  Stream<List<RepairRequestModel>> getAssignedJobs(String employeeId) {
    return _db
        .collection('repair_requests')
        .where('assignedEmployeeId', isEqualTo: employeeId)
        // Removed .orderBy to prevent needing a composite index
        .snapshots()
        .map((snapshot) {
          final list = snapshot.docs
              .map((doc) => RepairRequestModel.fromMap(doc.data(), doc.id))
              .toList();
          // Sort locally in Dart (descending by date)
          list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return list;
        });
  }

  // UPDATE: Status or assignment
  Future<void> updateRequestStatus(String requestId, String newStatus) async {
    await _db.collection('repair_requests').doc(requestId).update({'status': newStatus});
  }

  Future<void> assignEmployee(String requestId, String employeeId) async {
    await _db.collection('repair_requests').doc(requestId).update({
      'assignedEmployeeId': employeeId,
      'status': 'assigned',
    });
  }
}
