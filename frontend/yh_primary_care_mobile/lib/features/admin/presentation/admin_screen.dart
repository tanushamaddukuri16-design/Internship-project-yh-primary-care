import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../auth/providers/auth_providers.dart';
import '../data/models/staff_user.dart';
import '../providers/admin_providers.dart';

class AdminScreen extends ConsumerWidget {
  const AdminScreen({super.key});

  static const primaryColor = Color(0xFF8B89C1);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);
    final staffAsync = ref.watch(staffUsersProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(staffUsersProvider);
            await ref.read(staffUsersProvider.future);
          },
          child: staffAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => _AdminErrorState(
              message: error.toString().replaceFirst('Exception: ', ''),
              onRetry: () {
                ref.invalidate(staffUsersProvider);
              },
            ),
            data: (staffUsers) {
              final doctors = staffUsers
                  .where((user) => user.role == 'DOCTOR')
                  .length;
              final nurses = staffUsers
                  .where((user) => user.role == 'NURSE')
                  .length;
              final receptionists = staffUsers
                  .where((user) => user.role == 'RECEPTION')
                  .length;
              final active = staffUsers.where((user) => user.isActive).length;
              final inactive = staffUsers.length - active;

              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Admin Console',
                                style: TextStyle(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                currentUser?.fullName.isNotEmpty == true
                                    ? currentUser!.fullName
                                    : 'System Admin',
                                style: TextStyle(color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Logout',
                          onPressed: () async {
                            await ref
                                .read(authControllerProvider.notifier)
                                .logout();

                            if (context.mounted) {
                              context.go('/welcome');
                            }
                          },
                          icon: const Icon(Icons.logout),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _MetricCard(
                          label: 'Doctors',
                          value: doctors.toString(),
                          icon: Icons.medical_services_outlined,
                          color: const Color(0xFF2563EB),
                        ),
                        _MetricCard(
                          label: 'Nurses',
                          value: nurses.toString(),
                          icon: Icons.healing_outlined,
                          color: const Color(0xFF16A34A),
                        ),
                        _MetricCard(
                          label: 'Receptionists',
                          value: receptionists.toString(),
                          icon: Icons.contact_phone_outlined,
                          color: const Color(0xFFF59E0B),
                        ),
                        _MetricCard(
                          label: 'Active',
                          value: active.toString(),
                          icon: Icons.verified_user_outlined,
                          color: AdminScreen.primaryColor,
                        ),
                        _MetricCard(
                          label: 'Inactive',
                          value: inactive.toString(),
                          icon: Icons.block_outlined,
                          color: const Color(0xFFDC2626),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    const _CreateStaffCard(),

                    const SizedBox(height: 28),

                    const Text(
                      'Staff Users',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 16),

                    if (staffUsers.isEmpty)
                      const _EmptyStaffCard()
                    else
                      ...staffUsers.map(
                        (staffUser) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _StaffUserCard(staffUser: staffUser),
                        ),
                      ),

                    const SizedBox(height: 40),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CreateStaffCard extends ConsumerStatefulWidget {
  const _CreateStaffCard();

  @override
  ConsumerState<_CreateStaffCard> createState() => _CreateStaffCardState();
}

class _CreateStaffCardState extends ConsumerState<_CreateStaffCard> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String _role = 'DOCTOR';
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _SoftPanel(
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(top: 12),
        title: const Text(
          'Create Staff User',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        leading: const Icon(
          Icons.person_add_alt_1_outlined,
          color: AdminScreen.primaryColor,
        ),
        children: [
          _AdminTextField(label: 'Full Name', controller: _nameController),
          const SizedBox(height: 12),
          _AdminTextField(
            label: 'Email',
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 12),
          _AdminTextField(
            label: 'Temporary Password',
            controller: _passwordController,
            obscureText: true,
          ),
          const SizedBox(height: 12),
          _RoleDropdown(
            value: _role,
            onChanged: (role) {
              if (role == null) {
                return;
              }

              setState(() {
                _role = role;
              });
            },
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AdminScreen.primaryColor,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 54),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              onPressed: _isSaving ? null : _createStaffUser,
              icon: const Icon(Icons.save_outlined),
              label: Text(_isSaving ? 'Creating...' : 'Create User'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _createStaffUser() async {
    final fullName = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (fullName.length < 2 || email.isEmpty || password.length < 8) {
      _showMessage('Enter a name, email and password with at least 8 chars.');
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final session = ref.read(authControllerProvider).valueOrNull;

      if (session == null) {
        throw Exception('Sign in again before creating users.');
      }

      await ref
          .read(adminServiceProvider)
          .createStaffUser(
            token: session.token,
            fullName: fullName,
            email: email,
            password: password,
            role: _role,
          );

      ref.invalidate(staffUsersProvider);

      _nameController.clear();
      _emailController.clear();
      _passwordController.clear();

      _showMessage('User created.');
    } catch (error) {
      _showMessage(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _StaffUserCard extends ConsumerWidget {
  final StaffUser staffUser;

  const _StaffUserCard({required this.staffUser});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusColor = staffUser.isActive
        ? const Color(0xFF16A34A)
        : const Color(0xFFDC2626);

    return _SoftPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFF6F5FF),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  _roleIcon(staffUser.role),
                  color: AdminScreen.primaryColor,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      staffUser.fullName.isEmpty
                          ? staffUser.email
                          : staffUser.fullName,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      staffUser.email,
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
              _StatusPill(
                label: staffUser.isActive ? 'Active' : 'Inactive',
                color: statusColor,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _RolePill(role: staffUser.displayRole),
              const Spacer(),
              IconButton(
                tooltip: 'Edit',
                onPressed: () {
                  _showEditSheet(context, ref, staffUser);
                },
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                tooltip: 'Reset Password',
                onPressed: () {
                  _showResetPasswordDialog(context, ref, staffUser);
                },
                icon: const Icon(Icons.lock_reset_outlined),
              ),
              IconButton(
                tooltip: staffUser.isActive ? 'Deactivate' : 'Activate',
                onPressed: () {
                  _toggleActive(context, ref, staffUser);
                },
                icon: Icon(
                  staffUser.isActive
                      ? Icons.person_off_outlined
                      : Icons.person_add_alt_outlined,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EditStaffSheet extends StatefulWidget {
  final StaffUser staffUser;

  const _EditStaffSheet({required this.staffUser});

  @override
  State<_EditStaffSheet> createState() => _EditStaffSheetState();
}

class _EditStaffSheetState extends State<_EditStaffSheet> {
  late final _nameController = TextEditingController(
    text: widget.staffUser.fullName,
  );
  late final _emailController = TextEditingController(
    text: widget.staffUser.email,
  );
  late String _role = widget.staffUser.role == 'NURSE' ? 'NURSE' : widget.staffUser.role == 'RECEPTION' ? 'RECEPTION' : 'DOCTOR';
  late bool _isActive = widget.staffUser.isActive;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 24,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Edit Staff User',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 18),
            _AdminTextField(label: 'Full Name', controller: _nameController),
            const SizedBox(height: 12),
            _AdminTextField(
              label: 'Email',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),
            _RoleDropdown(
              value: _role,
              onChanged: (role) {
                if (role == null) {
                  return;
                }

                setState(() {
                  _role = role;
                });
              },
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Active'),
              value: _isActive,
              activeThumbColor: AdminScreen.primaryColor,
              onChanged: (value) {
                setState(() {
                  _isActive = value;
                });
              },
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminScreen.primaryColor,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(
                    context,
                    _StaffEditResult(
                      fullName: _nameController.text.trim(),
                      email: _emailController.text.trim(),
                      role: _role,
                      isActive: _isActive,
                    ),
                  );
                },
                icon: const Icon(Icons.save_outlined),
                label: const Text('Save Changes'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StaffEditResult {
  final String fullName;
  final String email;
  final String role;
  final bool isActive;

  _StaffEditResult({
    required this.fullName,
    required this.email,
    required this.role,
    required this.isActive,
  });
}

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      child: _SoftPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 14),
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 28,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(color: Colors.grey.shade600)),
          ],
        ),
      ),
    );
  }
}

class _AdminTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final bool obscureText;

  const _AdminTextField({
    required this.label,
    required this.controller,
    this.keyboardType,
    this.obscureText = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: const Color(0xFFF6F6F8),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: AdminScreen.primaryColor,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}

class _RoleDropdown extends StatelessWidget {
  final String value;
  final ValueChanged<String?> onChanged;

  const _RoleDropdown({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F6F8),
        borderRadius: BorderRadius.circular(18),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          iconEnabledColor: AdminScreen.primaryColor,
          items: const [
            DropdownMenuItem(value: 'DOCTOR', child: Text('Doctor')),
            DropdownMenuItem(value: 'NURSE', child: Text('Nurse')),
            DropdownMenuItem(value: 'RECEPTION', child: Text('Reception')),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _SoftPanel extends StatelessWidget {
  final Widget child;

  const _SoftPanel({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .04),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusPill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontWeight: FontWeight.w800),
      ),
    );
  }
}

class _RolePill extends StatelessWidget {
  final String role;

  const _RolePill({required this.role});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F5FF),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        role,
        style: const TextStyle(
          color: AdminScreen.primaryColor,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _EmptyStaffCard extends StatelessWidget {
  const _EmptyStaffCard();

  @override
  Widget build(BuildContext context) {
    return const _SoftPanel(
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(8),
          child: Text('No staff users yet.'),
        ),
      ),
    );
  }
}

class _AdminErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _AdminErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_outlined,
              size: 44,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 12),
            const Text(
              'Could not load admin console',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}

Future<void> _showEditSheet(
  BuildContext context,
  WidgetRef ref,
  StaffUser staffUser,
) async {
  final result = await showModalBottomSheet<_StaffEditResult>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => _EditStaffSheet(staffUser: staffUser),
  );

  if (result == null || !context.mounted) {
    return;
  }

  try {
    final session = ref.read(authControllerProvider).valueOrNull;

    if (session == null) {
      throw Exception('Sign in again before updating users.');
    }

    await ref
        .read(adminServiceProvider)
        .updateStaffUser(
          token: session.token,
          userId: staffUser.id,
          fullName: result.fullName,
          email: result.email,
          role: result.role,
          isActive: result.isActive,
        );

    ref.invalidate(staffUsersProvider);

    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('User updated.')));
    }
  } catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
  }
}

Future<void> _showResetPasswordDialog(
  BuildContext context,
  WidgetRef ref,
  StaffUser staffUser,
) async {
  final controller = TextEditingController();

  final password = await showDialog<String>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Reset Password'),
        content: TextField(
          controller: controller,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'New Password'),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, controller.text);
            },
            child: const Text('Save'),
          ),
        ],
      );
    },
  );

  controller.dispose();

  if (password == null || password.length < 8 || !context.mounted) {
    if (password != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password must be at least 8 chars.')),
      );
    }
    return;
  }

  try {
    final session = ref.read(authControllerProvider).valueOrNull;

    if (session == null) {
      throw Exception('Sign in again before resetting passwords.');
    }

    await ref
        .read(adminServiceProvider)
        .updateStaffUser(
          token: session.token,
          userId: staffUser.id,
          password: password,
        );

    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Password reset.')));
    }
  } catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
  }
}

Future<void> _toggleActive(
  BuildContext context,
  WidgetRef ref,
  StaffUser staffUser,
) async {
  try {
    final session = ref.read(authControllerProvider).valueOrNull;

    if (session == null) {
      throw Exception('Sign in again before updating users.');
    }

    if (staffUser.isActive) {
      await ref
          .read(adminServiceProvider)
          .deactivateStaffUser(token: session.token, userId: staffUser.id);
    } else {
      await ref
          .read(adminServiceProvider)
          .updateStaffUser(
            token: session.token,
            userId: staffUser.id,
            isActive: true,
          );
    }

    ref.invalidate(staffUsersProvider);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            staffUser.isActive ? 'User deactivated.' : 'User activated.',
          ),
        ),
      );
    }
  } catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
  }
}

IconData _roleIcon(String role) {
  return role == 'NURSE'
    ? Icons.healing_outlined
    : role == 'RECEPTION'
      ? Icons.contact_phone_outlined
      : Icons.medical_services_outlined;
}
