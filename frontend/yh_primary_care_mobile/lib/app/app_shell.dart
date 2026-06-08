import 'package:flutter/material.dart';

import '../features/dashboard/presentation/dashboard_screen.dart';
import '../features/patients/presentation/patients_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/qr/presentation/qr_scanner_screen.dart';
import '../core/widgets/custom_bottom_dock.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: Stack(
        children: [
          IndexedStack(
            index: currentIndex,
            children: [
              const DashboardScreen(),
              const PatientsScreen(),
              QRScannerScreen(isActive: currentIndex == 2),
              const ProfileScreen(),
            ],
          ),

          Positioned(
            left: 0,
            right: 0,
            bottom: 0,

            child: CustomBottomDock(
              currentIndex: currentIndex,

              onTap: (index) {
                setState(() {
                  currentIndex = index;
                });
              },
            ),
          ),
        ],
      ),
    );
  }
}
