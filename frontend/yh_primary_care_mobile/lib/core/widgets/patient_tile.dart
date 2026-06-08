import 'package:flutter/material.dart';

class PatientTile extends StatelessWidget {
  final String name;
  final String patientCode;
  final String subtitle;
  final Color color;
  final VoidCallback? onTap;

  const PatientTile({
    super.key,
    required this.name,
    required this.patientCode,
    required this.subtitle,
    required this.color,
    this.onTap
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,

      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color,
        ),

        title: Text(name),

        subtitle: Text(
          "$patientCode • $subtitle",
        ),

        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
        ),

        onTap: onTap,
      ),
    );
  }
}