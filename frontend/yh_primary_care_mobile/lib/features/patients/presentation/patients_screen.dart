import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../auth/providers/auth_providers.dart';

class PatientsScreen extends ConsumerWidget {
  const PatientsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final canRegister = user?.canRegisterPatients ?? false;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              const SizedBox(height: 10),

              const Text(
                "Patients",
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700),
              ),

              const SizedBox(height: 8),

              Text(
                "Manage registration and patient records",
                style: TextStyle(color: Colors.grey.shade600),
              ),

              const SizedBox(height: 30),

              if (canRegister) ...[
                _PatientActionCard(
                  title: "Register Patient",
                  subtitle: "Create a new patient record",
                  icon: Icons.person_add_alt_1,
                  onTap: () {
                    context.push('/patients/register');
                  },
                ),

                const SizedBox(height: 16),
              ],

              _PatientActionCard(
                title: "Search Patients",
                subtitle: "Find existing patient records",
                icon: Icons.search,
                onTap: () {
                  context.push('/patients/search');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PatientActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _PatientActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),

      onTap: onTap,

      child: Container(
        padding: const EdgeInsets.all(20),

        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .05),
              blurRadius: 20,
            ),
          ],
        ),

        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,

              decoration: BoxDecoration(
                color: const Color(0xFFF6F5FF),
                borderRadius: BorderRadius.circular(18),
              ),

              child: Icon(icon, color: const Color(0xFF8B89C1)),
            ),

            const SizedBox(width: 16),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(subtitle, style: TextStyle(color: Colors.grey.shade600)),
                ],
              ),
            ),

            const Icon(Icons.arrow_forward_ios, size: 16),
          ],
        ),
      ),
    );
  }
}
