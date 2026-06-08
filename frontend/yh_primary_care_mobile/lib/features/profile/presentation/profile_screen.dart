import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../auth/providers/auth_providers.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final displayName = user?.fullName.trim().isNotEmpty == true
        ? user!.fullName.trim()
        : 'Signed In';
    final displayRole = user?.displayRole ?? 'Clinical Team';

    return Scaffold(
      backgroundColor: Colors.white,

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),

          child: Column(
            children: [
              const SizedBox(height: 20),

              CircleAvatar(
                radius: 45,
                backgroundColor: const Color(0xFFF6F5FF),
                child: Text(
                  _initials(displayName),
                  style: const TextStyle(
                    color: Color(0xFF8B89C1),
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Text(
                displayName,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
              ),

              Text(
                "$displayRole - Emergency Department",
                style: TextStyle(color: Colors.grey.shade600),
              ),

              const SizedBox(height: 40),

              _ProfileTile(
                label: 'Full Name',
                value: displayName,
                icon: Icons.person_outline,
              ),

              _ProfileTile(
                label: 'Email',
                value: user?.email.isNotEmpty == true
                    ? user!.email
                    : 'No email available',
                icon: Icons.alternate_email,
              ),

              _ProfileTile(
                label: 'Role',
                value: displayRole,
                icon: Icons.badge_outlined,
              ),

              _ProfileTile(
                label: 'Department',
                value: 'Emergency Department',
                icon: Icons.local_hospital_outlined,
              ),

              SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  onPressed: () {
                    ref
                        .read(authControllerProvider.notifier)
                        .refreshCurrentUser();
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Refresh Profile'),
                ),
              ),

              const Spacer(),

              SizedBox(
                width: double.infinity,

                child: OutlinedButton(
                  onPressed: () async {
                    await ref.read(authControllerProvider.notifier).logout();

                    if (context.mounted) {
                      context.go('/welcome');
                    }
                  },

                  child: const Text("Logout"),
                ),
              ),

              const SizedBox(height: 120),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _ProfileTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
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
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFF6F5FF),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: const Color(0xFF8B89C1)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _initials(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList();

  if (parts.isEmpty) {
    return 'U';
  }

  if (parts.length == 1) {
    return parts.first.characters.first.toUpperCase();
  }

  return '${parts.first.characters.first}${parts.last.characters.first}'
      .toUpperCase();
}
