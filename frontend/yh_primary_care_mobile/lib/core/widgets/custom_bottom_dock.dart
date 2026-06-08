import 'package:flutter/material.dart';

class CustomBottomDock extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const CustomBottomDock({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const primaryColor = Color(0xFF8B89C1);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 16, right: 16, bottom: 16),

      padding: const EdgeInsets.all(8),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(30),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),

      child: Row(
        children: [
          Expanded(
            child: _DockItem(
              icon: Icons.home_rounded,
              label: "Dashboard",
              selected: currentIndex == 0,
              onTap: () => onTap(0),
            ),
          ),

          Expanded(
            child: _DockItem(
              icon: Icons.people_alt_rounded,
              label: "Patients",
              selected: currentIndex == 1,
              onTap: () => onTap(1),
            ),
          ),

          Expanded(
            child: _DockItem(
              icon: Icons.qr_code_scanner_rounded,
              label: "Scan",
              selected: currentIndex == 2,
              onTap: () => onTap(2),
            ),
          ),

          Expanded(
            child: _DockItem(
              icon: Icons.person_rounded,
              label: "Profile",
              selected: currentIndex == 3,
              onTap: () => onTap(3),
            ),
          ),
        ],
      ),
    );
  }
}

class _DockItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _DockItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  static const primaryColor = Color(0xFF8B89C1);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),

      onTap: onTap,

      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),

        padding: const EdgeInsets.symmetric(vertical: 10),

        decoration: BoxDecoration(
          color: selected
              ? primaryColor.withValues(alpha: 0.12)
              : Colors.transparent,

          borderRadius: BorderRadius.circular(18),
        ),

        child: Column(
          mainAxisSize: MainAxisSize.min,

          children: [
            Icon(icon, color: selected ? primaryColor : Colors.black, size: 22),

            const SizedBox(height: 4),

            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: selected ? primaryColor : Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
