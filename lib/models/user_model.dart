class UserModel {
  final String uid;
  final String name;
  final String email;
  final String role; // "supervisor" | "guard"
  final String nationalId;
  final String? phone;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    required this.nationalId,
    this.phone,
  });

  factory UserModel.fromMap(String uid, Map<String, dynamic> map) {
    return UserModel(
      uid:        uid,
      name:       map['name'] as String? ?? '',
      email:      map['email'] as String? ?? '',
      role:       map['role'] as String? ?? 'guard',
      nationalId: map['nationalId'] as String? ?? '',
      phone:      map['phone'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
    'name':       name,
    'email':      email,
    'role':       role,
    'nationalId': nationalId,
    'phone':      phone,
  };

  bool get isSupervisor => role == 'supervisor';
  bool get isGuard => role == 'guard';
}