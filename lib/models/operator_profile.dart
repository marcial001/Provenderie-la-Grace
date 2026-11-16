/// The signed-in operator, shown on the Profile screen and the dashboard header.
class OperatorProfile {
  const OperatorProfile({
    required this.name,
    required this.role,
    required this.phone,
    required this.avatarIndex,
    required this.isOnline,
    required this.salesTodayXaf,
  });

  final String name;

  /// Job role, e.g. "Manager".
  final String role;

  /// Contact number, stored as a plain string.
  final String phone;

  /// Index into `kAvatarPresets` selecting the current avatar.
  final int avatarIndex;

  /// Whether the operator is currently connected.
  final bool isOnline;

  /// Value of the operator's sales for today, in XAF.
  final int salesTodayXaf;

  /// Whether the operator has managerial/administrator permissions.
  bool get isAdmin {
    final String lower = role.toLowerCase();
    return lower.contains('manag') ||
        lower.contains('admin') ||
        lower.contains('gérant') ||
        lower.contains('gerant');
  }

  /// Whether the operator is a frontline cashier.
  bool get isCashier => !isAdmin;

  OperatorProfile copyWith({
    String? name,
    String? role,
    String? phone,
    int? avatarIndex,
    bool? isOnline,
    int? salesTodayXaf,
  }) {
    return OperatorProfile(
      name: name ?? this.name,
      role: role ?? this.role,
      phone: phone ?? this.phone,
      avatarIndex: avatarIndex ?? this.avatarIndex,
      isOnline: isOnline ?? this.isOnline,
      salesTodayXaf: salesTodayXaf ?? this.salesTodayXaf,
    );
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
        'name': name,
        'role': role,
        'phone': phone,
        'avatar_index': avatarIndex,
        'is_online': isOnline ? 1 : 0,
        'sales_today_xaf': salesTodayXaf,
      };

  factory OperatorProfile.fromMap(Map<String, dynamic> map) => OperatorProfile(
        name: map['name'] as String? ?? 'Opérateur',
        role: map['role'] as String? ?? 'Manager',
        phone: map['phone'] as String? ?? '656597174',
        avatarIndex: (map['avatar_index'] as num?)?.toInt() ?? 0,
        isOnline: ((map['is_online'] as num?)?.toInt() ?? 1) == 1,
        salesTodayXaf: (map['sales_today_xaf'] as num?)?.toInt() ?? 0,
      );
}
