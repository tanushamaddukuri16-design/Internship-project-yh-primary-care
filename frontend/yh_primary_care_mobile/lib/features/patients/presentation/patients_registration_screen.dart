import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/app_back_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../../dashboard/providers/dashboard_providers.dart';
import '../../auth/providers/auth_providers.dart';
import '../providers/patient_providers.dart';

class PatientRegistrationScreen extends ConsumerStatefulWidget {
  const PatientRegistrationScreen({super.key});

  @override
  ConsumerState<PatientRegistrationScreen> createState() =>
      _PatientRegistrationScreenState();
}

class _PatientRegistrationScreenState
    extends ConsumerState<PatientRegistrationScreen> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _ageController = TextEditingController();
  final _phoneController = TextEditingController();

  String gender = "Male";
  bool _isSubmitting = false;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _ageController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const AppBackButton(),
        title: const Text("Register Patient"),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            const Text(
              "Register Patient",
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700),
            ),

            const SizedBox(height: 8),

            Text(
              "Create a new patient record",
              style: TextStyle(color: Colors.grey.shade600),
            ),

            const SizedBox(height: 30),

            AppTextField(label: "First Name", controller: _firstNameController),

            const SizedBox(height: 16),

            AppTextField(label: "Last Name", controller: _lastNameController),

            const SizedBox(height: 16),

            AppTextField(
              label: "Age",
              controller: _ageController,
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              initialValue: gender,

              decoration: InputDecoration(
                labelText: "Gender",

                filled: true,
                fillColor: const Color(0xFFF6F6F8),

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),

                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
              ),

              items: const [
                DropdownMenuItem(value: "Male", child: Text("Male")),
                DropdownMenuItem(value: "Female", child: Text("Female")),
                DropdownMenuItem(value: "Other", child: Text("Other")),
              ],

              onChanged: (value) {
                if (value == null) {
                  return;
                }

                setState(() {
                  gender = value;
                });
              },
            ),

            const SizedBox(height: 16),

            AppTextField(
              label: "Phone Number",
              controller: _phoneController,
              keyboardType: TextInputType.phone,
            ),

            const SizedBox(height: 32),

            PrimaryButton(
              text: _isSubmitting ? "Saving Patient..." : "Save Patient",
              onPressed: _submitPatient,
            ),

            const SizedBox(height: 140),
          ],
        ),
      ),
    );
  }

  Future<void> _submitPatient() async {
    if (_isSubmitting) {
      return;
    }

    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    final phone = _phoneController.text.trim();
    final age = int.tryParse(_ageController.text.trim());

    if (firstName.length < 2) {
      _showMessage('First name must be at least 2 characters.');
      return;
    }

    if (age == null || age <= 0) {
      _showMessage('Enter a valid age.');
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final session = ref.read(authControllerProvider).valueOrNull;

      if (session == null) {
        throw Exception('Sign in before registering patients.');
      }

      final patient = await ref
          .read(patientServiceProvider)
          .createPatient(
            token: session.token,
            firstName: firstName,
            lastName: lastName,
            age: age,
            gender: gender,
            phone: phone,
          );

      ref.invalidate(patientsProvider);
      ref.invalidate(dashboardProvider);

      if (!mounted) {
        return;
      }

      final openDetails = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text("Patient Registered"),
          content: Text(patient.patientCode),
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

      _clearForm();

      if (!mounted) {
        return;
      }

      if (openDetails == true) {
        context.push(
          Uri(
            path: '/patients/details',
            queryParameters: {'patientId': patient.id},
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

  void _clearForm() {
    _firstNameController.clear();
    _lastNameController.clear();
    _ageController.clear();
    _phoneController.clear();

    setState(() {
      gender = "Male";
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}
