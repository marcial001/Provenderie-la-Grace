/// Operator user entity for Manager/Cashier access control and CRUD.
class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.role,
    required this.phone,
    required this.pin,
    this.isActive = true,
    this.avatarIndex = 0,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String role; // 'Manager' or 'Cashier'
  final String phone;
  final String pin;
  final bool isActive;
  final int avatarIndex;
  final DateTime createdAt;

  bool get isManager => role.toLowerCase() == 'manager';
  bool get isCashier => !isManager;

  AppUser copyWith({
    String? id,
    String? name,
    String? role,
    String? phone,
    String? pin,
    bool? isActive,
    int? avatarIndex,
    DateTime? createdAt,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      phone: phone ?? this.phone,
      pin: pin ?? this.pin,
      isActive: isActive ?? this.isActive,
      avatarIndex: avatarIndex ?? this.avatarIndex,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'role': role,
      'phone': phone,
      'pin': pin,
      'is_active': isActive ? 1 : 0,
      'avatar_index': avatarIndex,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      id: map['id'] as String,
      name: map['name'] as String,
      role: map['role'] as String,
      phone: map['phone'] as String? ?? '',
      pin: map['pin'] as String? ?? '1234',
      isActive: (map['is_active'] as int? ?? 1) == 1,
      avatarIndex: map['avatar_index'] as int? ?? 0,
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
