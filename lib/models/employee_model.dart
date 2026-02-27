class EmployeeModel {
  final String uid;
  final String email;
  final String role; // should be 'employee'
  final String specialty;
  final int assignedJobsCount;
  final int completedJobsCount;

  EmployeeModel({
    required this.uid,
    required this.email,
    required this.role,
    this.specialty = 'General Repair',
    this.assignedJobsCount = 0,
    this.completedJobsCount = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'role': role,
      'specialty': specialty,
      'assignedJobsCount': assignedJobsCount,
      'completedJobsCount': completedJobsCount,
    };
  }

  factory EmployeeModel.fromMap(Map<String, dynamic> map, String uid) {
    return EmployeeModel(
      uid: uid,
      email: map['email'] ?? '',
      role: map['role'] ?? 'employee',
      specialty: map['specialty'] ?? 'General Repair',
      assignedJobsCount: map['assignedJobsCount'] ?? 0,
      completedJobsCount: map['completedJobsCount'] ?? 0,
    );
  }
}
