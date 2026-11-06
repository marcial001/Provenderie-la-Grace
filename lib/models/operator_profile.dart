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
}
