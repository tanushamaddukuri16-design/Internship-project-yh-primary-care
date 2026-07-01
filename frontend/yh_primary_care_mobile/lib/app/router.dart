import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/welcome_screen.dart';
import '../features/auth/presentation/role_selection_screen.dart';
import '../features/auth/presentation/role_login_screen.dart';
import '../features/auth/providers/auth_providers.dart';
import '../features/Reception/presentation/reception_screen.dart';
import '../features/admin/presentation/admin_screen.dart';
import '../features/patients/presentation/patients_registration_screen.dart';
import '../features/patients/presentation/patient_details_screen.dart';
import '../features/patients/presentation/vitals_screen.dart';
import '../features/patients/presentation/patient_search_screen.dart';

import 'app_shell.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authControllerProvider);

  return GoRouter(
    initialLocation: '/welcome',
    redirect: (context, state) {
      final path = state.uri.path;
      final isPublicRoute =
          path == '/welcome' ||
          path == '/roles' ||
          path == '/login' ||
          path.startsWith('/login/');

      if (authState.isLoading && !authState.hasValue) {
        return null;
      }

      final session = authState.valueOrNull;

      if (session == null) {
        return isPublicRoute ? null : '/welcome';
      }

      final user = session.user;

      if (isPublicRoute) {
        return user.isAdmin ? '/admin' : '/home';
      }

      if (user.isAdmin) {
        return path == '/admin' ? null : '/admin';
      }

      if (path == '/admin') {
        return '/home';
      }

      if (path == '/patients/register' && !user.canRegisterPatients) {
        return '/home';
      }

      if (user.isReception && path != '/reception') {
        return '/reception';
      }

      if (path == '/patients/vitals' && !user.canRecordVitals) {
        return '/home';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),

      GoRoute(
        path: '/roles',
        builder: (context, state) => const RoleSelectionScreen(),
      ),

      GoRoute(
        path: '/login/doctor',
        builder: (context, state) => const RoleLoginScreen(
          role: 'Doctor',
          description:
              'Review patients, triage assessments and critical alerts.',
          icon: Icons.medical_services,
        ),
      ),

      GoRoute(
        path: '/login/nurse',
        builder: (context, state) => const RoleLoginScreen(
          role: 'Nurse',
          description: 'Record vitals and support clinical intake.',
          icon: Icons.healing,
        ),
      ),
      GoRoute(
        path: '/login/reception',
        builder: (context, state) => const RoleLoginScreen(
          role: 'Reception',
          description: 'Register patients and generate patient IDs.',
          icon: Icons.desk,
        ),
      ),

      GoRoute(
        path: '/login/admin',
        builder: (context, state) => const RoleLoginScreen(
          role: 'Admin',
          description: 'Manage users, reports and system settings.',
          icon: Icons.admin_panel_settings,
        ),
      ),

      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),

      GoRoute(path: '/home', builder: (context, state) => const AppShell()),

      GoRoute(path: '/admin', builder: (context, state) => const AdminScreen()),

      GoRoute(
        path: '/reception',
        builder: (context, state) => const ReceptionScreen(),
      ),

      GoRoute(
        path: '/patients/register',
        builder: (context, state) => const PatientRegistrationScreen(),
      ),

      GoRoute(
        path: '/patients/details',
        builder: (context, state) {
          final patientId =
              state.uri.queryParameters['patientId'] ??
              (state.extra is String ? state.extra as String : null);

          return PatientDetailsScreen(patientId: patientId);
        },
      ),

      GoRoute(
        path: '/patients/vitals',
        builder: (context, state) {
          final patientId =
              state.uri.queryParameters['patientId'] ??
              (state.extra is String ? state.extra as String : null);

          return VitalsScreen(patientId: patientId);
        },
      ),

      GoRoute(
        path: '/patients/search',
        builder: (context, state) => const PatientSearchScreen(),
      ),
    ],
  );
});
