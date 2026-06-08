import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/add_note_sheet.dart';
import '../../../core/widgets/app_back_button.dart';
import '../../../core/widgets/vital_tile.dart';
import '../../auth/providers/auth_providers.dart';
import '../../dashboard/providers/dashboard_providers.dart';
import '../data/models/patient.dart';
import '../data/models/patient_details.dart';
import '../data/models/patient_note.dart';
import '../providers/patient_providers.dart';

class PatientDetailsScreen extends ConsumerWidget {
  final String? patientId;

  const PatientDetailsScreen({super.key, required this.patientId});

  static const primaryColor = Color(0xFF8B89C1);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = patientId;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const AppBackButton(),
        title: const Text("Patient Details"),
      ),
      body: id == null || id.isEmpty
          ? const _MissingPatientState()
          : _PatientDetailsBody(patientId: id),
    );
  }
}

class _PatientDetailsBody extends ConsumerWidget {
  final String patientId;

  const _PatientDetailsBody({required this.patientId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailsProvider = patientDetailsProvider(patientId);
    final notesProvider = patientNotesProvider(patientId);
    final detailsAsync = ref.watch(detailsProvider);

    return detailsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => _DetailsErrorState(
        onRetry: () {
          ref.invalidate(detailsProvider);
        },
      ),
      data: (details) {
        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(detailsProvider);
            ref.invalidate(notesProvider);
            await ref.read(detailsProvider.future);
            await ref.read(notesProvider.future);
          },
          child: _PatientDetailsContent(patientId: patientId, details: details),
        );
      },
    );
  }
}

class _PatientDetailsContent extends ConsumerWidget {
  final String patientId;
  final PatientDetails details;

  const _PatientDetailsContent({
    required this.patientId,
    required this.details,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final patient = details.patient;
    final notesProvider = patientNotesProvider(patientId);
    final notesAsync = ref.watch(notesProvider);
    final currentUser = ref.watch(currentUserProvider);

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _PatientSummaryCard(
            patient: patient,
            latestTriage: details.latestTriage,
          ),

          if (patient.qrCode?.isNotEmpty == true) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                onPressed: () {
                  _showPatientQrDialog(context, patient);
                },
                icon: const Icon(Icons.qr_code_2),
                label: const Text('View QR'),
              ),
            ),
          ],

          const SizedBox(height: 30),

          const _SectionTitle("Care Status"),

          const SizedBox(height: 16),

          _StatusManagementCard(
            patientId: patientId,
            currentStatus: patient.status,
            canManageStatus: currentUser?.canManagePatientStatus ?? false,
          ),

          const SizedBox(height: 30),

          const _SectionTitle("Latest Vitals"),

          const SizedBox(height: 16),

          _LatestVitalsGrid(vitals: details.latestVitals),

          const SizedBox(height: 30),

          const _SectionTitle("Latest Triage"),

          const SizedBox(height: 16),

          _LatestTriageCard(triage: details.latestTriage),

          const SizedBox(height: 30),

          const _SectionTitle("Actions"),

          const SizedBox(height: 16),

          _ActionButtons(
            patientId: patient.id,
            canAddNotes: currentUser?.canAddNotes ?? false,
            canRecordVitals: currentUser?.canRecordVitals ?? false,
            onAddNote: () async {
              if (currentUser?.canAddNotes != true) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Only doctors can save clinical notes.'),
                  ),
                );
                return;
              }

              final note = await showAddNoteSheet(context);

              if (note == null) {
                return;
              }

              if (!context.mounted) {
                return;
              }

              final session = ref.read(authControllerProvider).valueOrNull;

              if (session == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Sign in before saving clinical notes.'),
                  ),
                );
                return;
              }

              try {
                await ref
                    .read(patientServiceProvider)
                    .addPatientNote(
                      patientId: patientId,
                      token: session.token,
                      note: note,
                    );

                ref.invalidate(notesProvider);

                if (!context.mounted) {
                  return;
                }

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Clinical note saved.')),
                );
              } catch (error) {
                if (!context.mounted) {
                  return;
                }

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      error.toString().replaceFirst('Exception: ', ''),
                    ),
                  ),
                );
              }
            },
          ),

          const SizedBox(height: 30),

          const _SectionTitle("Clinical Notes"),

          const SizedBox(height: 16),

          _ClinicalNotesList(
            notesAsync: notesAsync,
            onRetry: () {
              ref.invalidate(notesProvider);
            },
          ),

          const SizedBox(height: 30),

          const _SectionTitle("Triage History"),

          const SizedBox(height: 16),

          _TriageHistoryList(history: details.triageHistory),

          const SizedBox(height: 140),
        ],
      ),
    );
  }
}

class _PatientSummaryCard extends StatelessWidget {
  final Patient patient;
  final TriageAssessment? latestTriage;

  const _PatientSummaryCard({
    required this.patient,
    required this.latestTriage,
  });

  @override
  Widget build(BuildContext context) {
    final priority = latestTriage?.priorityLevel ?? patient.priority;
    final priorityColor = _priorityColor(priority);
    final patientName = patient.fullName.isEmpty
        ? patient.patientCode
        : patient.fullName;

    return _SoftCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _PriorityBadge(priority: priority, color: priorityColor),
              const Spacer(),
              Flexible(
                child: Text(
                  patient.patientCode,
                  textAlign: TextAlign.end,
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          Text(
            patientName,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
          ),

          const SizedBox(height: 6),

          Text(
            '${patient.age} Years - ${patient.gender}',
            style: TextStyle(color: Colors.grey.shade600),
          ),

          if (patient.phone != null && patient.phone!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(patient.phone!, style: TextStyle(color: Colors.grey.shade600)),
          ],
        ],
      ),
    );
  }
}

class _StatusManagementCard extends ConsumerStatefulWidget {
  final String patientId;
  final String currentStatus;
  final bool canManageStatus;

  const _StatusManagementCard({
    required this.patientId,
    required this.currentStatus,
    required this.canManageStatus,
  });

  @override
  ConsumerState<_StatusManagementCard> createState() =>
      _StatusManagementCardState();
}

class _StatusManagementCardState extends ConsumerState<_StatusManagementCard> {
  static const _statuses = [
    'WAITING',
    'IN_TREATMENT',
    'OBSERVATION',
    'ADMITTED',
    'DISCHARGED',
  ];

  late String _selectedStatus = _normalizeStatus(widget.currentStatus);
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void didUpdateWidget(covariant _StatusManagementCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.currentStatus != widget.currentStatus && !_isSaving) {
      _selectedStatus = _normalizeStatus(widget.currentStatus);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Current status',
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              _StatusPill(status: _selectedStatus),
            ],
          ),

          if (widget.canManageStatus) ...[
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFF6F6F8),
                borderRadius: BorderRadius.circular(18),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedStatus,
                  isExpanded: true,
                  iconEnabledColor: PatientDetailsScreen.primaryColor,
                  items: _statuses
                      .map(
                        (status) => DropdownMenuItem(
                          value: status,
                          child: Text(_statusLabel(status)),
                        ),
                      )
                      .toList(),
                  onChanged: _isSaving ? null : _updateStatus,
                ),
              ),
            ),
          ],

          if (_isSaving) ...[
            const SizedBox(height: 12),
            const LinearProgressIndicator(),
          ],

          if (_errorMessage != null) ...[
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline,
                  color: Color(0xFFDC2626),
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(
                      color: Color(0xFFDC2626),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _updateStatus(String? nextStatus) async {
    if (nextStatus == null || nextStatus == _selectedStatus || _isSaving) {
      return;
    }

    final previousStatus = _selectedStatus;

    setState(() {
      _selectedStatus = nextStatus;
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final session = ref.read(authControllerProvider).valueOrNull;

      if (session == null) {
        throw Exception('Sign in before updating patient status.');
      }

      await ref
          .read(patientServiceProvider)
          .updatePatientStatus(
            patientId: widget.patientId,
            token: session.token,
            status: nextStatus,
          );

      ref.invalidate(patientDetailsProvider(widget.patientId));
      ref.invalidate(patientsProvider);
      ref.invalidate(dashboardProvider);
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _selectedStatus = previousStatus;
        _errorMessage = error.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }
}

class _LatestVitalsGrid extends StatelessWidget {
  final VitalSigns? vitals;

  const _LatestVitalsGrid({required this.vitals});

  @override
  Widget build(BuildContext context) {
    final latest = vitals;

    if (latest == null) {
      return const _EmptyDataCard(
        icon: Icons.monitor_heart_outlined,
        title: 'No vitals recorded',
        subtitle: 'Vitals will appear here after a nurse records them.',
      );
    }

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.4,
      children: [
        VitalTile(label: "BP", value: latest.bloodPressure),
        VitalTile(label: "HR", value: _formatInt(latest.heartRate)),
        VitalTile(label: "SpO2", value: _formatPercent(latest.spo2)),
        VitalTile(label: "Temp", value: _formatTemperature(latest.temperature)),
        VitalTile(label: "RR", value: _formatInt(latest.respiratoryRate)),
        VitalTile(label: "GCS", value: _formatInt(latest.gcs)),
      ],
    );
  }
}

class _LatestTriageCard extends StatelessWidget {
  final TriageAssessment? triage;

  const _LatestTriageCard({required this.triage});

  @override
  Widget build(BuildContext context) {
    final latest = triage;

    if (latest == null) {
      return const _EmptyDataCard(
        icon: Icons.assignment_outlined,
        title: 'No triage assessment',
        subtitle: 'Priority will be calculated after vitals are submitted.',
      );
    }

    final color = _priorityColor(latest.priorityLevel);

    return _SoftCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _PriorityBadge(priority: latest.priorityLevel, color: color),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Severity Score ${latest.severityScore}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  latest.assessmentReason.isEmpty
                      ? 'No assessment reason available.'
                      : latest.assessmentReason,
                  style: TextStyle(color: Colors.grey.shade700),
                ),

                if (latest.calculatedAt != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _formatDateTime(latest.calculatedAt),
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButtons extends StatelessWidget {
  final String patientId;
  final bool canAddNotes;
  final bool canRecordVitals;
  final VoidCallback onAddNote;

  const _ActionButtons({
    required this.patientId,
    required this.canAddNotes,
    required this.canRecordVitals,
    required this.onAddNote,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (canRecordVitals)
          Expanded(
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: PatientDetailsScreen.primaryColor,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              onPressed: () {
                context.push(
                  Uri(
                    path: '/patients/vitals',
                    queryParameters: {'patientId': patientId},
                  ).toString(),
                );
              },
              icon: const Icon(Icons.monitor_heart),
              label: const Text("Add Vitals"),
            ),
          ),

        if (canRecordVitals && canAddNotes) const SizedBox(width: 12),

        if (canAddNotes)
          Expanded(
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              onPressed: onAddNote,
              icon: const Icon(Icons.note_add),
              label: const Text("Add Note"),
            ),
          ),
      ],
    );
  }
}

class _ClinicalNotesList extends StatelessWidget {
  final AsyncValue<List<PatientNote>> notesAsync;
  final VoidCallback onRetry;

  const _ClinicalNotesList({required this.notesAsync, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return notesAsync.when(
      loading: () => const _LoadingDataCard(),
      error: (error, _) =>
          _InlineErrorCard(title: 'Could not load notes', onRetry: onRetry),
      data: (notes) {
        if (notes.isEmpty) {
          return const _EmptyDataCard(
            icon: Icons.note_alt_outlined,
            title: 'No clinical notes',
            subtitle: 'Doctor notes will appear here after they are saved.',
          );
        }

        return Column(
          children: notes.map((note) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _NoteCard(note: note),
            );
          }).toList(),
        );
      },
    );
  }
}

class _NoteCard extends StatelessWidget {
  final PatientNote note;

  const _NoteCard({required this.note});

  @override
  Widget build(BuildContext context) {
    final author = [
      note.authorName,
      note.authorRole,
    ].where((value) => value != null && value.isNotEmpty).join(' - ');

    return _SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            note.note,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
          ),
          if (author.isNotEmpty || note.createdAt != null) ...[
            const SizedBox(height: 8),
            Text(
              [
                if (author.isNotEmpty) author,
                if (note.createdAt != null) _formatDateTime(note.createdAt),
              ].join(' - '),
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
          ],
        ],
      ),
    );
  }
}

class _TriageHistoryList extends StatelessWidget {
  final List<TriageAssessment> history;

  const _TriageHistoryList({required this.history});

  @override
  Widget build(BuildContext context) {
    if (history.isEmpty) {
      return const _EmptyDataCard(
        icon: Icons.history,
        title: 'No triage history',
        subtitle: 'Completed triage assessments will appear here.',
      );
    }

    return Column(
      children: history.map((triage) {
        final color = _priorityColor(triage.priorityLevel);

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _SoftCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _PriorityBadge(priority: triage.priorityLevel, color: color),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Score ${triage.severityScore}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        triage.assessmentReason.isEmpty
                            ? 'No assessment reason available.'
                            : triage.assessmentReason,
                        style: TextStyle(color: Colors.grey.shade700),
                      ),

                      if (triage.calculatedAt != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _formatDateTime(triage.calculatedAt),
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
    );
  }
}

class _SoftCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _SoftCard({
    required this.child,
    this.padding = const EdgeInsets.all(18),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .04),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _PriorityBadge extends StatelessWidget {
  final String priority;
  final Color color;

  const _PriorityBadge({required this.priority, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        priority,
        style: TextStyle(color: color, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String status;

  const _StatusPill({required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F5FF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _statusLabel(status),
        style: const TextStyle(
          color: PatientDetailsScreen.primaryColor,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _EmptyDataCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _EmptyDataCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return _SoftCard(
      child: Column(
        children: [
          Icon(icon, size: 42, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }
}

class _LoadingDataCard extends StatelessWidget {
  const _LoadingDataCard();

  @override
  Widget build(BuildContext context) {
    return const _SoftCard(
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(8),
          child: CircularProgressIndicator(),
        ),
      ),
    );
  }
}

class _InlineErrorCard extends StatelessWidget {
  final String title;
  final VoidCallback onRetry;

  const _InlineErrorCard({required this.title, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return _SoftCard(
      child: Column(
        children: [
          Icon(Icons.cloud_off_outlined, size: 42, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}

class _MissingPatientState extends StatelessWidget {
  const _MissingPatientState();

  @override
  Widget build(BuildContext context) {
    return const _CenteredMessage(
      icon: Icons.person_search,
      title: 'No patient selected',
      message: 'Open a patient from search to view details.',
    );
  }
}

class _DetailsErrorState extends StatelessWidget {
  final VoidCallback onRetry;

  const _DetailsErrorState({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_outlined,
              size: 44,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 12),
            const Text(
              'Could not load patient details',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
            ),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}

class _CenteredMessage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;

  const _CenteredMessage({
    required this.icon,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 44, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
            ),
            const SizedBox(height: 6),
            Text(
              message,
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
      return PatientDetailsScreen.primaryColor;
  }
}

String _formatInt(int? value) {
  return value?.toString() ?? '--';
}

String _formatPercent(int? value) {
  return value == null ? '--' : '$value%';
}

String _formatTemperature(double? value) {
  if (value == null) {
    return '--';
  }

  return '${value.toStringAsFixed(1)} C';
}

void _showPatientQrDialog(BuildContext context, Patient patient) {
  final patientName = patient.fullName.isEmpty
      ? patient.patientCode
      : patient.fullName;
  final qrImageBytes = _decodeQrDataUrl(patient.qrCode);

  showDialog<void>(
    context: context,
    builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: const Text('Patient QR'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            patientName,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            patient.patientCode,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade600),
          ),
          const SizedBox(height: 18),
          if (qrImageBytes == null)
            const Icon(Icons.qr_code_2, size: 180)
          else
            Image.memory(qrImageBytes, width: 220, height: 220),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text('Close'),
        ),
      ],
    ),
  );
}

Uint8List? _decodeQrDataUrl(String? qrCode) {
  final value = qrCode?.trim();

  if (value == null || value.isEmpty) {
    return null;
  }

  final markerIndex = value.indexOf('base64,');

  if (markerIndex == -1) {
    return null;
  }

  try {
    return base64Decode(value.substring(markerIndex + 'base64,'.length));
  } catch (_) {
    return null;
  }
}

String _normalizeStatus(String status) {
  final normalized = status.trim().toUpperCase();

  switch (normalized) {
    case 'WAITING':
    case 'IN_TREATMENT':
    case 'OBSERVATION':
    case 'ADMITTED':
    case 'DISCHARGED':
      return normalized;
    default:
      return 'WAITING';
  }
}

String _statusLabel(String status) {
  final normalized = _normalizeStatus(status);

  switch (normalized) {
    case 'WAITING':
      return 'Waiting';
    case 'IN_TREATMENT':
      return 'In Treatment';
    case 'OBSERVATION':
      return 'Observation';
    case 'ADMITTED':
      return 'Admitted';
    case 'DISCHARGED':
      return 'Discharged';
    default:
      return normalized;
  }
}

String _formatDateTime(DateTime? value) {
  if (value == null) {
    return '';
  }

  return DateFormat('dd MMM, hh:mm a').format(value.toLocal());
}
