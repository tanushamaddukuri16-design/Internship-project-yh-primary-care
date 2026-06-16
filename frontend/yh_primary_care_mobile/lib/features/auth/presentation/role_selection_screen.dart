import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  static const primaryColor = Color(0xFF8B89C1);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),

              Center(
                child: Image.asset(
                  'assets/images/yashoda-hospitals-logo.png',
                  height: 80,
                ),
              ),

              const SizedBox(height: 40),

              const Text(
                "Who Are You?",
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700),
              ),

              const SizedBox(height: 8),

              Text(
                "Choose your role to continue",
                style: TextStyle(color: Colors.grey.shade600, fontSize: 15),
              ),

              const SizedBox(height: 32),

              _RoleCard(
                icon: Icons.medical_services,
                title: "Doctor",
                subtitle: "Review patients & provide care",
                onTap: () {
                  context.push('/login/doctor');
                },
              ),

              const SizedBox(height: 20),

              _RoleCard(
                icon: Icons.healing,
                title: "Nurse",
                subtitle: "Register patients & record vitals",
                onTap: () {
                  context.push('/login/nurse');
                },
              ),

              const SizedBox(height: 20),

              _RoleCard(
                icon: Icons.admin_panel_settings,
                title: "Admin",
                subtitle: "Manage users & system settings",
                onTap: () {
                  context.push('/login/admin');
                },
              ),
              const SizedBox(height: 20),

                _RoleCard(
                  icon: Icons.admin_panel_settings,
                  title: "Admin",
                  subtitle: "Manage users & system settings",
                  onTap: () {
                    context.push('/login/admin');
                  },
                ),

                const SizedBox(height: 20),

                _RoleCard(
                  icon: Icons.desk,
                  title: "Reception",
                  subtitle: "Register patients & generate IDs",
                  onTap: () {
                    context.push('/login/reception');
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _RoleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  static const primaryColor = Color(0xFF8B89C1);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,

      borderRadius: BorderRadius.circular(24),

      child: InkWell(
        borderRadius: BorderRadius.circular(24),

        onTap: onTap,

        child: Container(
          padding: const EdgeInsets.all(20),

          decoration: BoxDecoration(
            color: Colors.white,

            borderRadius: BorderRadius.circular(24),

            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),

          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,

                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.12),

                  borderRadius: BorderRadius.circular(18),
                ),

                child: Icon(icon, color: primaryColor),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      subtitle,
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),

              Container(
                width: 42,
                height: 42,

                decoration: const BoxDecoration(
                  color: primaryColor,
                  shape: BoxShape.circle,
                ),

                child: const Icon(
                  Icons.arrow_forward,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
