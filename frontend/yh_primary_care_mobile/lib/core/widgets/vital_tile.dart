import 'package:flutter/material.dart';

class VitalTile extends StatelessWidget {
  final String label;
  final String value;

  const VitalTile({
    super.key,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(20),
      ),

      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight:
                  FontWeight.w700,
            ),
          ),

          const SizedBox(height: 4),

          Text(label),
        ],
      ),
    );
  }
}