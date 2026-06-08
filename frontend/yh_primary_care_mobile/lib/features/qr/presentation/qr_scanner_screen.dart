import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../auth/providers/auth_providers.dart';
import '../../patients/providers/patient_providers.dart';

class QRScannerScreen extends ConsumerStatefulWidget {
  final bool isActive;

  const QRScannerScreen({super.key, required this.isActive});

  @override
  ConsumerState<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends ConsumerState<QRScannerScreen> {
  late final MobileScannerController _controller = MobileScannerController(
    autoStart: false,
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: const [BarcodeFormat.qrCode],
  );

  bool _isResolvingScan = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    if (widget.isActive) {
      Future.microtask(_startScanner);
    }
  }

  @override
  void didUpdateWidget(covariant QRScannerScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isActive && !oldWidget.isActive) {
      _startScanner();
    }

    if (!widget.isActive && oldWidget.isActive) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isActive) {
      return const _ScannerInactiveState();
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Scan Patient'),
        actions: [
          IconButton(
            tooltip: 'Restart camera',
            onPressed: _startScanner,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _handleBarcode,
            onDetectError: (error, _) {
              setState(() {
                _errorMessage = error.toString();
              });
            },
          ),
          const _ScannerFrame(),
          Align(
            alignment: Alignment.bottomCenter,
            child: _ScannerStatusPanel(
              controller: _controller,
              isResolvingScan: _isResolvingScan,
              errorMessage: _errorMessage,
              onRetry: _startScanner,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _startScanner() async {
    if (!mounted || !widget.isActive) {
      return;
    }

    setState(() {
      _errorMessage = null;
      _isResolvingScan = false;
    });

    try {
      await _controller.start();
    } on MobileScannerException catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _errorMessage = error.errorCode.message;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _errorMessage = error.toString();
      });
    }
  }

  Future<void> _handleBarcode(BarcodeCapture capture) async {
    if (_isResolvingScan) {
      return;
    }

    final rawValue = capture.barcodes
        .map((barcode) => barcode.rawValue ?? barcode.displayValue)
        .where((value) => value != null && value.trim().isNotEmpty)
        .cast<String>()
        .firstOrNull;

    if (rawValue == null) {
      return;
    }

    setState(() {
      _isResolvingScan = true;
      _errorMessage = null;
    });

    await _controller.stop();

    try {
      final session = ref.read(authControllerProvider).valueOrNull;

      if (session == null) {
        throw Exception('Sign in before scanning patient QR codes.');
      }

      final scannedReference = _parseScannedPatientReference(rawValue);

      if (scannedReference.patientId != null) {
        if (!mounted) {
          return;
        }

        await context.push(
          Uri(
            path: '/patients/details',
            queryParameters: {'patientId': scannedReference.patientId!},
          ).toString(),
        );
        return;
      }

      final patients = await ref
          .read(patientServiceProvider)
          .searchPatients(scannedReference.lookupValue, token: session.token);

      final patient = patients
          .where(
            (patient) =>
                patient.patientCode.toLowerCase() ==
                scannedReference.lookupValue.toLowerCase(),
          )
          .firstOrNull;

      final resolvedPatient = patient ?? patients.firstOrNull;

      if (resolvedPatient == null) {
        throw Exception('No patient found for this QR code.');
      }

      if (!mounted) {
        return;
      }

      await context.push(
        Uri(
          path: '/patients/details',
          queryParameters: {'patientId': resolvedPatient.id},
        ).toString(),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    } finally {
      if (mounted && widget.isActive) {
        setState(() {
          _isResolvingScan = false;
        });

        await _startScanner();
      }
    }
  }
}

class _ScannerInactiveState extends StatelessWidget {
  const _ScannerInactiveState();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(backgroundColor: Colors.black);
  }
}

class _ScannerFrame extends StatelessWidget {
  const _ScannerFrame();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 280,
        height: 280,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.white, width: 3),
          borderRadius: BorderRadius.circular(24),
        ),
      ),
    );
  }
}

class _ScannerStatusPanel extends StatelessWidget {
  final MobileScannerController controller;
  final bool isResolvingScan;
  final String? errorMessage;
  final VoidCallback onRetry;

  const _ScannerStatusPanel({
    required this.controller,
    required this.isResolvingScan,
    required this.errorMessage,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 32),
      color: Colors.black.withValues(alpha: .62),
      child: ValueListenableBuilder<MobileScannerState>(
        valueListenable: controller,
        builder: (context, state, _) {
          final error = errorMessage ?? state.error?.errorCode.message;
          final cameraMessage = state.isRunning
              ? 'Point the camera at a patient QR code.'
              : 'Starting camera...';
          final message = isResolvingScan
              ? 'Opening patient...'
              : error ?? cameraMessage;

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isResolvingScan || (!state.isRunning && error == null))
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: CircularProgressIndicator(color: Colors.white),
                ),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (error != null) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white),
                  ),
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Try Again'),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _ScannedPatientReference {
  final String lookupValue;
  final String? patientId;

  const _ScannedPatientReference({required this.lookupValue, this.patientId});
}

_ScannedPatientReference _parseScannedPatientReference(String rawValue) {
  final trimmed = rawValue.trim();

  final jsonReference = _parseJsonReference(trimmed);

  if (jsonReference != null) {
    return jsonReference;
  }

  final uriReference = _parseUriReference(trimmed);

  if (uriReference != null) {
    return uriReference;
  }

  final patientCodeMatch = RegExp(
    r'PAT-\d{4}-\d{6}',
    caseSensitive: false,
  ).firstMatch(trimmed);

  if (patientCodeMatch != null) {
    return _ScannedPatientReference(lookupValue: patientCodeMatch.group(0)!);
  }

  if (_looksLikeUuid(trimmed)) {
    return _ScannedPatientReference(lookupValue: trimmed, patientId: trimmed);
  }

  return _ScannedPatientReference(lookupValue: trimmed);
}

_ScannedPatientReference? _parseJsonReference(String value) {
  try {
    final decoded = jsonDecode(value);

    if (decoded is! Map) {
      return null;
    }

    final patientId = _firstStringValue(decoded, [
      'patientId',
      'patient_id',
      'id',
    ]);

    if (patientId != null && _looksLikeUuid(patientId)) {
      return _ScannedPatientReference(
        lookupValue: patientId,
        patientId: patientId,
      );
    }

    final patientCode = _firstStringValue(decoded, [
      'patientCode',
      'patient_code',
      'code',
    ]);

    if (patientCode != null) {
      return _ScannedPatientReference(lookupValue: patientCode);
    }
  } catch (_) {
    return null;
  }

  return null;
}

_ScannedPatientReference? _parseUriReference(String value) {
  final uri = Uri.tryParse(value);

  if (uri == null || (!uri.hasScheme && !value.contains('/'))) {
    return null;
  }

  final patientId =
      uri.queryParameters['patientId'] ?? uri.queryParameters['id'];

  if (patientId != null && _looksLikeUuid(patientId)) {
    return _ScannedPatientReference(
      lookupValue: patientId,
      patientId: patientId,
    );
  }

  final patientCode =
      uri.queryParameters['patientCode'] ??
      uri.queryParameters['patient_code'] ??
      uri.queryParameters['code'];

  if (patientCode != null && patientCode.trim().isNotEmpty) {
    return _ScannedPatientReference(lookupValue: patientCode.trim());
  }

  final lastSegment = uri.pathSegments
      .where((segment) => segment.trim().isNotEmpty)
      .lastOrNull;

  if (lastSegment == null) {
    return null;
  }

  if (_looksLikeUuid(lastSegment)) {
    return _ScannedPatientReference(
      lookupValue: lastSegment,
      patientId: lastSegment,
    );
  }

  if (lastSegment.toUpperCase().startsWith('PAT-')) {
    return _ScannedPatientReference(lookupValue: lastSegment);
  }

  return null;
}

String? _firstStringValue(Map<dynamic, dynamic> map, List<String> keys) {
  for (final key in keys) {
    final value = map[key];

    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
  }

  return null;
}

bool _looksLikeUuid(String value) {
  return RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
    caseSensitive: false,
  ).hasMatch(value.trim());
}
