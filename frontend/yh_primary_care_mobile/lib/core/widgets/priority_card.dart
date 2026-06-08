import 'package:flutter/material.dart';

class PriorityCard extends StatelessWidget {
  final String title;
  final String count;
  final String subtitle;
  final Color color;
  final bool selected;
  final VoidCallback? onTap;

  const PriorityCard({
    super.key,
    required this.title,
    required this.count,
    required this.subtitle,
    required this.color,
    this.selected = false,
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
          height: 150,

          decoration: BoxDecoration(
            color: selected ? color.withValues(alpha: 0.06) : Colors.white,

            borderRadius: BorderRadius.circular(24),

            border: Border.all(
              color: color.withValues(alpha: selected ? 0.60 : 0.20),
              width: selected ? 2 : 1.5,
            ),

            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),

          child: Padding(
            padding: const EdgeInsets.all(18),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Row(
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                    const Spacer(),
                    Icon(Icons.arrow_forward_ios, color: color, size: 14),
                  ],
                ),

                const Spacer(),

                Text(
                  "$count Patients",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
