import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/providers/auth_providers.dart';
import '../data/models/patient.dart';
import '../data/models/patient_details.dart';
import '../data/models/patient_note.dart';
import '../data/patient_service.dart';

final patientServiceProvider = Provider<PatientService>((ref) {
  return PatientService();
});

final patientsProvider = FutureProvider<List<Patient>>((ref) async {
  final service = ref.read(patientServiceProvider);
  final session = ref.watch(authControllerProvider).valueOrNull;

  if (session == null) {
    throw Exception('Sign in to view patients');
  }

  return service.getPatients(token: session.token);
});

final patientSearchQueryProvider = StateProvider.autoDispose<String>((ref) {
  return '';
});

final patientSearchResultsProvider = FutureProvider.autoDispose<List<Patient>>((
  ref,
) async {
  final query = ref.watch(patientSearchQueryProvider).trim();
  final service = ref.read(patientServiceProvider);
  final session = ref.watch(authControllerProvider).valueOrNull;

  if (session == null) {
    throw Exception('Sign in to search patients');
  }

  if (query.isEmpty) {
    return ref.watch(patientsProvider.future);
  }

  return service.searchPatients(query, token: session.token);
});

final patientDetailsProvider = FutureProvider.autoDispose
    .family<PatientDetails, String>((ref, patientId) {
      final service = ref.read(patientServiceProvider);
      final session = ref.watch(authControllerProvider).valueOrNull;

      if (session == null) {
        throw Exception('Sign in to view patient details');
      }

      return service.getPatientDetails(patientId, token: session.token);
    });

final patientNotesProvider = FutureProvider.autoDispose
    .family<List<PatientNote>, String>((ref, patientId) {
      final service = ref.read(patientServiceProvider);
      final session = ref.watch(authControllerProvider).valueOrNull;

      if (session == null) {
        throw Exception('Sign in to view clinical notes');
      }

      return service.getPatientNotes(patientId, token: session.token);
    });
