import 'package:flutter/material.dart';

class CriticalPatientCard extends StatelessWidget {
  final String name;
  final String patientId;
  final String vital;
  final String waitTime;
  final Color badgeColor;
  final VoidCallback? onTap;

  const CriticalPatientCard({
    super.key,
    required this.name,
    required this.patientId,
    required this.vital,
    required this.waitTime,
    this.badgeColor = const Color(0xFFDC2626),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(18),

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

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  Icon(Icons.arrow_forward_ios, size: 14, color: badgeColor),
                ],
              ),

              const SizedBox(height: 4),

              Text(patientId),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(child: Text(vital)),

                  const SizedBox(width: 12),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),

                    decoration: BoxDecoration(
                      color: badgeColor.withValues(alpha: .12),

                      borderRadius: BorderRadius.circular(20),
                    ),

                    child: Text(
                      waitTime,
                      style: TextStyle(
                        color: badgeColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
