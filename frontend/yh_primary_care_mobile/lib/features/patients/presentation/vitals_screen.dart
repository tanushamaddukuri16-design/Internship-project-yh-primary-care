import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/app_back_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../../dashboard/providers/dashboard_providers.dart';
import '../../auth/providers/auth_providers.dart';
import '../data/models/triage_result.dart';
import '../providers/patient_providers.dart';

class VitalsScreen extends ConsumerStatefulWidget {
  final String? patientId;

  const VitalsScreen({super.key, required this.patientId});

  @override
  ConsumerState<VitalsScreen> createState() => _VitalsScreenState();
}

class _VitalsScreenState extends ConsumerState<VitalsScreen> {
  final _systolicBpController = TextEditingController();
  final _diastolicBpController = TextEditingController();
  final _heartRateController = TextEditingController();
  final _spo2Controller = TextEditingController();
  final _temperatureController = TextEditingController();
  final _respiratoryRateController = TextEditingController();
  final _gcsController = TextEditingController();
  final _symptomsController = TextEditingController();

  bool _isSubmitting = false;

  @override
  void dispose() {
    _systolicBpController.dispose();
    _diastolicBpController.dispose();
    _heartRateController.dispose();
    _spo2Controller.dispose();
    _temperatureController.dispose();
    _respiratoryRateController.dispose();
    _gcsController.dispose();
    _symptomsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final patientId = widget.patientId;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const AppBackButton(),
        title: const Text("Record Vitals"),
      ),
      body: patientId == null || patientId.isEmpty
          ? const _MissingPatientState()
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Record Vitals",
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    "Enter patient vital signs",
                    style: TextStyle(color: Colors.grey.shade600),
                  ),

                  const SizedBox(height: 30),

                  const _SectionTitle("Blood Pressure"),

                  const SizedBox(height: 12),

                  AppTextField(
                    label: "Systolic BP",
                    hintText: "90 - 120 mmHg",
                    controller: _systolicBpController,
                    keyboardType: TextInputType.number,
                  ),

                  const SizedBox(height: 16),

                  AppTextField(
                    label: "Diastolic BP",
                    hintText: "60 - 80 mmHg",
                    controller: _diastolicBpController,
                    keyboardType: TextInputType.number,
                  ),

                  const SizedBox(height: 24),

                  const _SectionTitle("Cardiovascular"),

                  const SizedBox(height: 12),

                  AppTextField(
                    label: "Heart Rate",
                    hintText: "60 - 100 bpm",
                    controller: _heartRateController,
                    keyboardType: TextInputType.number,
                  ),

                  const SizedBox(height: 24),

                  const _SectionTitle("Oxygenation"),

                  const SizedBox(height: 12),

                  AppTextField(
                    label: "SpO2",
                    hintText: "95 - 100 %",
                    controller: _spo2Controller,
                    keyboardType: TextInputType.number,
                  ),

                  const SizedBox(height: 24),

                  const _SectionTitle("Temperature"),

                  const SizedBox(height: 12),

                  AppTextField(
                    label: "Temperature",
                    hintText: "36.5 - 37.5 C",
                    controller: _temperatureController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),

                  const SizedBox(height: 24),

                  const _SectionTitle("Respiratory"),

                  const SizedBox(height: 12),

                  AppTextField(
                    label: "Respiratory Rate",
                    hintText: "12 - 20 breaths/min",
                    controller: _respiratoryRateController,
                    keyboardType: TextInputType.number,
                  ),

                  const SizedBox(height: 24),

                  const _SectionTitle("Neurological"),

                  const SizedBox(height: 12),

                  AppTextField(
                    label: "GCS",
                    hintText: "15 alert / normal",
                    controller: _gcsController,
                    keyboardType: TextInputType.number,
                  ),

                  const SizedBox(height: 16),

                  AppTextField(
                    label: "Symptoms",
                    controller: _symptomsController,
                    maxLines: 4,
                  ),

                  const SizedBox(height: 32),

                  PrimaryButton(
                    text: _isSubmitting ? "Saving Vitals..." : "Save Vitals",
                    onPressed: _submitVitals,
                  ),

                  const SizedBox(height: 140),
                ],
              ),
            ),
    );
  }

  Future<void> _submitVitals() async {
    if (_isSubmitting) {
      return;
    }

    final patientId = widget.patientId;

    if (patientId == null || patientId.isEmpty) {
      _showMessage('Open a patient before recording vitals.');
      return;
    }

    final systolicBp = _readInt('systolic BP', _systolicBpController);
    if (systolicBp == null) return;

    final diastolicBp = _readInt('diastolic BP', _diastolicBpController);
    if (diastolicBp == null) return;

    final heartRate = _readInt('heart rate', _heartRateController);
    if (heartRate == null) return;

    final spo2 = _readInt('SpO2', _spo2Controller, min: 0, max: 100);
    if (spo2 == null) return;

    final temperature = _readDouble('temperature', _temperatureController);
    if (temperature == null) return;

    final respiratoryRate = _readInt(
      'respiratory rate',
      _respiratoryRateController,
    );
    if (respiratoryRate == null) return;

    final gcs = _readInt('GCS', _gcsController, min: 3, max: 15);
    if (gcs == null) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      final session = ref.read(authControllerProvider).valueOrNull;

      if (session == null) {
        throw Exception('Sign in before recording vitals.');
      }

      final result = await ref
          .read(patientServiceProvider)
          .submitVitals(
            token: session.token,
            patientId: patientId,
            systolicBp: systolicBp,
            diastolicBp: diastolicBp,
            heartRate: heartRate,
            temperature: temperature,
            spo2: spo2,
            respiratoryRate: respiratoryRate,
            gcs: gcs,
            symptoms: _symptomsController.text.trim(),
          );

      ref.invalidate(patientDetailsProvider(patientId));
      ref.invalidate(patientsProvider);
      ref.invalidate(dashboardProvider);

      if (!mounted) {
        return;
      }

      final viewDetails = await _showTriageDialog(result);

      _clearForm();

      if (!mounted) {
        return;
      }

      if (viewDetails == true) {
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
          return;
        }

        context.go(
          Uri(
            path: '/patients/details',
            queryParameters: {'patientId': patientId},
          ).toString(),
        );
      }
    } catch (error) {
      if (!mounted) {
        return;
      }

      _showMessage(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  int? _readInt(
    String label,
    TextEditingController controller, {
    int min = 1,
    int? max,
  }) {
    final value = int.tryParse(controller.text.trim());

    if (value == null || value < min || (max != null && value > max)) {
      final range = max == null ? 'at least $min' : 'between $min and $max';
      _showMessage('Enter a valid $label ($range).');
      return null;
    }

    return value;
  }

  double? _readDouble(
    String label,
    TextEditingController controller, {
    double min = 0,
  }) {
    final value = double.tryParse(controller.text.trim());

    if (value == null || value <= min) {
      _showMessage('Enter a valid $label.');
      return null;
    }

    return value;
  }

  Future<bool?> _showTriageDialog(TriageResult result) {
    final priorityColor = _priorityColor(result.priority);

    return showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text("Priority Assigned"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.warning_rounded, color: priorityColor, size: 56),
            const SizedBox(height: 12),
            Text(
              result.priority,
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: priorityColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Score ${result.score}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              result.reason.isEmpty ? 'Vitals saved.' : result.reason,
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context, false);
            },
            child: const Text("Close"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context, true);
            },
            child: const Text("View Details"),
          ),
        ],
      ),
    );
  }

  void _clearForm() {
    _systolicBpController.clear();
    _diastolicBpController.clear();
    _heartRateController.clear();
    _spo2Controller.clear();
    _temperatureController.clear();
    _respiratoryRateController.clear();
    _gcsController.clear();
    _symptomsController.clear();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
    );
  }
}

class _MissingPatientState extends StatelessWidget {
  const _MissingPatientState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.person_search, size: 44, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            const Text(
              'No patient selected',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
            ),
            const SizedBox(height: 6),
            Text(
              'Open a patient before recording vitals.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }
}

Color _priorityColor(String priority) {
  switch (priority.toUpperCase()) {
    case 'P1':
      return const Color(0xFFDC2626);
    case 'P2':
      return const Color(0xFFF59E0B);
    case 'P3':
      return const Color(0xFFEAB308);
    case 'P4':
      return const Color(0xFF16A34A);
    default:
      return const Color(0xFF8B89C1);
  }
}
