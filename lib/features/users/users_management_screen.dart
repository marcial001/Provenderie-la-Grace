import 'package:flutter/material.dart';

import '../../components/avatar_circle.dart';
import '../../models/app_user.dart';
import '../../state/app_state.dart';
import '../../state/app_state_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../profile/widgets/avatar_picker_sheet.dart';

/// Screen allowing the Manager/Admin to control (CRUD) application users.
///
/// Accessible by double-tapping the app logo in the header.
class UsersManagementScreen extends StatefulWidget {
  const UsersManagementScreen({super.key});

  @override
  State<UsersManagementScreen> createState() => _UsersManagementScreenState();
}

class _UsersManagementScreenState extends State<UsersManagementScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openUserDialog({AppUser? existingUser}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext ctx) => _UserFormSheet(
        existingUser: existingUser,
      ),
    );
  }

  void _confirmDeleteUser(BuildContext context, AppState state, AppUser user) {
    if (user.id == 'usr-admin-1') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible de supprimer le compte Gérant principal.'),
          backgroundColor: AppColors.alert,
        ),
      );
      return;
    }

    showDialog<void>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: AppRadius.controlBorder),
        title: const Text('Confirmer la suppression', style: AppText.sectionTitle),
        content: Text(
          'Voulez-vous vraiment supprimer l\'utilisateur "${user.name}" (${user.role}) ?',
          style: AppText.body,
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Annuler', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.alert,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              state.deleteUser(user.id);
            },
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = AppStateScope.of(context);
    if (state.isCashier) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          title: const Text('Accès Restreint'),
        ),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.xl),
            child: Text(
              'Accès réservé exclusivement aux administrateurs (Gérants).',
              style: AppText.bodyStrong,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final List<AppUser> allUsers = state.users;
    final List<AppUser> filteredUsers = allUsers.where((AppUser u) {
      if (_searchQuery.isEmpty) return true;
      final String q = _searchQuery.toLowerCase();
      return u.name.toLowerCase().contains(q) ||
          u.phone.toLowerCase().contains(q) ||
          u.role.toLowerCase().contains(q);
    }).toList();

    final int managerCount = allUsers.where((AppUser u) => u.isManager).length;
    final int cashierCount = allUsers.where((AppUser u) => u.isCashier).length;
    final int activeCount = allUsers.where((AppUser u) => u.isActive).length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Gestion des Utilisateurs',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.person_add_alt_1),
            tooltip: 'Ajouter un utilisateur',
            onPressed: () => _openUserDialog(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Nouvel utilisateur'),
        onPressed: () => _openUserDialog(),
      ),
      body: Column(
        children: <Widget>[
          // Header Search & Filters
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            color: AppColors.surface,
            child: Column(
              children: <Widget>[
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Rechercher par nom, téléphone, rôle...',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    isDense: true,
                    filled: true,
                    fillColor: AppColors.chipBackground,
                    border: OutlineInputBorder(
                      borderRadius: AppRadius.controlBorder,
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.sm,
                    ),
                  ),
                  onChanged: (String val) {
                    setState(() => _searchQuery = val.trim());
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                // Stats Badges
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: <Widget>[
                      _StatBadge(
                        label: 'Total: ${allUsers.length}',
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      _StatBadge(
                        label: 'Gérants: $managerCount',
                        color: const Color(0xFF6B21A8),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      _StatBadge(
                        label: 'Caissiers: $cashierCount',
                        color: const Color(0xFF0284C7),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      _StatBadge(
                        label: 'Actifs: $activeCount',
                        color: const Color(0xFF059669),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // User Cards List
          Expanded(
            child: filteredUsers.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          const Icon(
                            Icons.people_outline,
                            size: 48,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            _searchQuery.isEmpty
                                ? 'Aucun utilisateur configuré'
                                : 'Aucun résultat trouvé pour "$_searchQuery"',
                            style: AppText.bodyStrong,
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.md,
                      80,
                    ),
                    itemCount: filteredUsers.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (BuildContext ctx, int index) {
                      final AppUser user = filteredUsers[index];
                      return _UserCard(
                        user: user,
                        onEdit: () => _openUserDialog(existingUser: user),
                        onDelete: () => _confirmDeleteUser(context, state, user),
                        onToggleStatus: () {
                          state.updateUser(
                            user.copyWith(isActive: !user.isActive),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  const _StatBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  const _UserCard({
    required this.user,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleStatus,
  });

  final AppUser user;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onToggleStatus;

  @override
  Widget build(BuildContext context) {
    final bool isManager = user.isManager;
    final Color roleColor =
        isManager ? const Color(0xFF6B21A8) : const Color(0xFF0284C7);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(
          color: user.isActive
              ? AppColors.border
              : AppColors.textMuted.withValues(alpha: 0.3),
        ),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x0A0F172A),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Avatar
          AvatarCircle(
            presetIndex: user.avatarIndex,
            size: 46,
            showRing: false,
          ),
          const SizedBox(width: AppSpacing.md),

          // User info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        user.name,
                        style: AppText.itemTitle.copyWith(
                          fontSize: 14,
                          color: user.isActive
                              ? AppColors.textPrimary
                              : AppColors.textMuted,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    // Role badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: roleColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                        border:
                            Border.all(color: roleColor.withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        user.role,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: roleColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxs),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xxs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Icon(
                          Icons.phone_outlined,
                          size: 13,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          user.phone,
                          style: AppText.caption,
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Icon(
                          Icons.pin_outlined,
                          size: 13,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(width: 4),
                        const Text(
                          'PIN: ••••',
                          style: AppText.caption,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: <Widget>[
                    // Active status badge
                    GestureDetector(
                      onTap: onToggleStatus,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: user.isActive
                              ? const Color(0xFFECFDF5)
                              : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: user.isActive
                                ? const Color(0xFFA7F3D0)
                                : const Color(0xFFCBD5E1),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              user.isActive
                                  ? Icons.check_circle
                                  : Icons.remove_circle_outline,
                              size: 11,
                              color: user.isActive
                                  ? const Color(0xFF059669)
                                  : AppColors.textMuted,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              user.isActive ? 'Actif' : 'Inactif',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: user.isActive
                                    ? const Color(0xFF059669)
                                    : AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Spacer(),
                    // Edit button
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      tooltip: 'Modifier',
                      color: AppColors.primary,
                      constraints: const BoxConstraints(),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      onPressed: onEdit,
                    ),
                    // Delete button
                    if (user.id != 'usr-admin-1')
                      IconButton(
                        icon: const Icon(Icons.delete_outline, size: 18),
                        tooltip: 'Supprimer',
                        color: AppColors.alert,
                        constraints: const BoxConstraints(),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        onPressed: onDelete,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _UserFormSheet extends StatefulWidget {
  const _UserFormSheet({this.existingUser});

  final AppUser? existingUser;

  @override
  State<_UserFormSheet> createState() => _UserFormSheetState();
}

class _UserFormSheetState extends State<_UserFormSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _pinController;
  late String _role;
  late bool _isActive;
  late int _avatarIndex;

  @override
  void initState() {
    super.initState();
    final AppUser? u = widget.existingUser;
    _nameController = TextEditingController(text: u?.name ?? '');
    _phoneController = TextEditingController(text: u?.phone ?? '+237 ');
    _pinController = TextEditingController(text: u?.pin ?? '');
    _role = u?.role ?? 'Cashier';
    _isActive = u?.isActive ?? true;
    _avatarIndex = u?.avatarIndex ?? 0;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  void _save(AppState state) {
    if (!_formKey.currentState!.validate()) return;

    final String name = _nameController.text.trim();
    final String phone = _phoneController.text.trim();
    final String pin = _pinController.text.trim();

    if (widget.existingUser != null) {
      final AppUser updated = widget.existingUser!.copyWith(
        name: name,
        phone: phone,
        pin: pin,
        role: _role,
        isActive: _isActive,
        avatarIndex: _avatarIndex,
      );
      state.updateUser(updated);
    } else {
      final AppUser created = AppUser(
        id: 'usr-${DateTime.now().microsecondsSinceEpoch}',
        name: name,
        role: _role,
        phone: phone,
        pin: pin,
        isActive: _isActive,
        avatarIndex: _avatarIndex,
        createdAt: DateTime.now(),
      );
      state.addUser(created);
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = AppStateScope.of(context);
    final bool isEdit = widget.existingUser != null;
    final MediaQueryData mediaQuery = MediaQuery.of(context);
    final double keyboardHeight = mediaQuery.viewInsets.bottom;
    final double systemBottom = mediaQuery.viewPadding.bottom;
    final double bottomPadding = keyboardHeight > 0
        ? keyboardHeight + AppSpacing.md
        : (systemBottom > 0 ? systemBottom + AppSpacing.md : AppSpacing.xl);

    return Material(
      color: AppColors.surface,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      child: SafeArea(
        top: false,
        bottom: true,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            bottomPadding,
          ),
          child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Header
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      isEdit
                          ? 'Modifier l\'utilisateur'
                          : 'Ajouter un utilisateur',
                      style: AppText.sectionTitle,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              // Avatar preview & selector
              Center(
                child: GestureDetector(
                  onTap: () {
                    showModalBottomSheet<void>(
                      context: context,
                      builder: (BuildContext ctx) => AvatarPickerSheet(
                        selectedIndex: _avatarIndex,
                        onSelected: (int idx) {
                          setState(() => _avatarIndex = idx);
                        },
                      ),
                    );
                  },
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: <Widget>[
                      AvatarCircle(
                        presetIndex: _avatarIndex,
                        size: 64,
                        showRing: true,
                      ),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.edit,
                          size: 14,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Center(
                child: Text(
                  'Appuyer pour changer d\'avatar',
                  style: AppText.caption.copyWith(fontSize: 11),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Name field
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Nom complet *',
                  prefixIcon: const Icon(Icons.person_outline),
                  border: OutlineInputBorder(
                    borderRadius: AppRadius.controlBorder,
                  ),
                ),
                validator: (String? val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Veuillez saisir un nom';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),

              // Phone field
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'Numéro de téléphone *',
                  prefixIcon: const Icon(Icons.phone_outlined),
                  border: OutlineInputBorder(
                    borderRadius: AppRadius.controlBorder,
                  ),
                ),
                validator: (String? val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Veuillez saisir un numéro';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),

              // PIN Code field (4 digits)
              TextFormField(
                controller: _pinController,
                keyboardType: TextInputType.number,
                maxLength: 4,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Code PIN (4 chiffres) *',
                  prefixIcon: const Icon(Icons.lock_outline),
                  border: OutlineInputBorder(
                    borderRadius: AppRadius.controlBorder,
                  ),
                  counterText: '',
                ),
                validator: (String? val) {
                  if (val == null || val.trim().length != 4) {
                    return 'Le code PIN doit comporter exactement 4 chiffres';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),

              // Role Selection
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  const Text('Rôle :', style: AppText.bodyStrong),
                  ChoiceChip(
                    label: const Text('Caissier'),
                    selected: _role == 'Cashier',
                    onSelected: (bool sel) {
                      if (sel) setState(() => _role = 'Cashier');
                    },
                    selectedColor:
                        const Color(0xFF0284C7).withValues(alpha: 0.2),
                  ),
                  ChoiceChip(
                    label: const Text('Gérant (Admin)'),
                    selected: _role == 'Manager',
                    onSelected: (bool sel) {
                      if (sel) setState(() => _role = 'Manager');
                    },
                    selectedColor:
                        const Color(0xFF6B21A8).withValues(alpha: 0.2),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),

              // Active status toggle
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Compte actif', style: AppText.body),
                subtitle: Text(
                  _isActive
                      ? 'L\'utilisateur peut se connecter et opérer'
                      : 'Accès temporairement suspendu',
                  style: AppText.caption,
                ),
                value: _isActive,
                activeThumbColor: AppColors.primary,
                onChanged: (bool val) {
                  setState(() => _isActive = val);
                },
              ),
              const SizedBox(height: AppSpacing.lg),

              // Submit button
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: AppRadius.controlBorder,
                  ),
                ),
                onPressed: () => _save(state),
                child: Text(
                  isEdit ? 'Enregistrer les modifications' : 'Créer l\'utilisateur',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
      ),
    ),
  );
}
}
