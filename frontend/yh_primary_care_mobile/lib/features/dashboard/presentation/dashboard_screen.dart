import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../data/models/dashboard_model.dart';
import '../providers/dashboard_providers.dart';
import '../../auth/providers/auth_providers.dart';
import '../../../core/widgets/priority_card.dart';
import '../../../core/widgets/critical_patient_card.dart';
import '../../../core/widgets/recent_patient_card.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  static const primaryColor = Color(0xFF8B89C1);

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  final _queueSectionKey = GlobalKey();
  String _selectedPriority = 'P1';

  @override
  Widget build(BuildContext context) {
    final dashboardAsync = ref.watch(dashboardProvider);
    final currentUser = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: Colors.white,

      body: dashboardAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),

        error: (e, _) => Center(child: Text(e.toString())),

        data: (dashboard) {
          final queuePatients = dashboard.patients
              .where(
                (patient) =>
                    patient.priority.toUpperCase() == _selectedPriority,
              )
              .toList();
          final recentPatients = [...dashboard.patients]
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  const Text(
                    "Good Morning 👋",
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    currentUser?.fullName.isEmpty == false
                        ? currentUser!.fullName
                        : "Clinical Team",
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    currentUser == null
                        ? "Emergency Department"
                        : "${currentUser.displayRole} - Emergency Department",
                    style: TextStyle(color: Colors.grey.shade600),
                  ),

                  const SizedBox(height: 28),

                  _buildCriticalBanner(
                    dashboard.p1,
                    onTap: () {
                      _selectPriority('P1');
                    },
                  ),

                  const SizedBox(height: 32),

                  const Text(
                    "Priority Overview",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                  ),

                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: PriorityCard(
                          title: "P1",
                          count: dashboard.p1.toString(),
                          subtitle: "Critical",
                          color: const Color(0xFFDC2626),
                          selected: _selectedPriority == 'P1',
                          onTap: () {
                            _selectPriority('P1');
                          },
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: PriorityCard(
                          title: "P2",
                          count: dashboard.p2.toString(),
                          subtitle: "Severe",
                          color: const Color(0xFFF59E0B),
                          selected: _selectedPriority == 'P2',
                          onTap: () {
                            _selectPriority('P2');
                          },
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: PriorityCard(
                          title: "P3",
                          count: dashboard.p3.toString(),
                          subtitle: "Moderate",
                          color: const Color(0xFFEAB308),
                          selected: _selectedPriority == 'P3',
                          onTap: () {
                            _selectPriority('P3');
                          },
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: PriorityCard(
                          title: "P4",
                          count: dashboard.p4.toString(),
                          subtitle: "Stable",
                          color: const Color(0xFF16A34A),
                          selected: _selectedPriority == 'P4',
                          onTap: () {
                            _selectPriority('P4');
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: PriorityCard(
                          title: "P5",
                          count: dashboard.p5.toString(),
                          subtitle: "Non-Urgent",
                          color: const Color(0xFF2563EB),
                          selected: _selectedPriority == 'P5',
                          onTap: () {
                            _selectPriority('P5');
                          },
                        ),
                      ),

                      const SizedBox(width: 12),

                      const Spacer(),
                    ],
                  ),

                  const SizedBox(height: 32),

                  Row(
                    key: _queueSectionKey,
                    children: [
                      Expanded(
                        child: Text(
                          _priorityQueueTitle(_selectedPriority),
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      _PriorityFilterPill(priority: _selectedPriority),
                    ],
                  ),

                  const SizedBox(height: 16),

                  if (queuePatients.isEmpty)
                    _EmptyDashboardCard(
                      icon: Icons.person_search,
                      title: 'No ${_selectedPriority.toUpperCase()} patients',
                    )
                  else
                    ...queuePatients.map(
                      (patient) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: CriticalPatientCard(
                          name: _patientName(patient),
                          patientId: patient.patientCode,
                          vital: _statusLabel(patient.status),
                          waitTime: patient.priority,
                          badgeColor: _priorityColor(patient.priority),
                          onTap: () {
                            _openPatientDetails(context, patient.id);
                          },
                        ),
                      ),
                    ),

                  const SizedBox(height: 32),

                  const Text(
                    "Recently Registered",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                  ),

                  const SizedBox(height: 16),

                  ...recentPatients.map(
                    (patient) => RecentPatientCard(
                      name: _patientName(patient),
                      patientId: patient.patientCode,
                      timeAgo: _timeAgo(patient.createdAt),
                      onTap: () {
                        _openPatientDetails(context, patient.id);
                      },
                    ),
                  ),

                  const SizedBox(height: 120),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _selectPriority(String priority) {
    setState(() {
      _selectedPriority = priority;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final queueContext = _queueSectionKey.currentContext;

      if (queueContext == null) {
        return;
      }

      Scrollable.ensureVisible(
        queueContext,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        alignment: 0.05,
      );
    });
  }

  void _openPatientDetails(BuildContext context, String patientId) {
    context.push(
      Uri(
        path: '/patients/details',
        queryParameters: {'patientId': patientId},
      ).toString(),
    );
  }

  Widget _buildCriticalBanner(int p1Count, {required VoidCallback onTap}) {
    return Material(
      color: const Color(0xFFFEE2E2),
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),

          child: Row(
            children: [
              const Icon(
                Icons.warning_rounded,
                color: Color(0xFFDC2626),
                size: 40,
              ),

              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    const Text(
                      "Critical Alert",
                      style: TextStyle(
                        color: Color(0xFFDC2626),
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text("$p1Count Patients Awaiting Review"),
                  ],
                ),
              ),

              const Icon(Icons.arrow_forward_ios, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _PriorityFilterPill extends StatelessWidget {
  final String priority;

  const _PriorityFilterPill({required this.priority});

  @override
  Widget build(BuildContext context) {
    final color = _priorityColor(priority);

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

class _EmptyDashboardCard extends StatelessWidget {
  final IconData icon;
  final String title;

  const _EmptyDashboardCard({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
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
      child: Row(
        children: [
          Icon(icon, color: Colors.grey.shade400),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: Colors.grey.shade700,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _priorityQueueTitle(String priority) {
  switch (priority.toUpperCase()) {
    case 'P1':
      return 'Critical Patients';
    case 'P2':
      return 'Severe Patients';
    case 'P3':
      return 'Moderate Patients';
     case 'P4':
      return 'Stable Patients';
    case 'P5':
      return 'Non-Urgent Patients';
    default:
      return '$priority Patients';
  }
}

String _patientName(DashboardPatient patient) {
  return patient.name.isEmpty ? patient.patientCode : patient.name;
}

String _statusLabel(String status) {
  final words = status
      .trim()
      .split(RegExp(r'[_\s-]+'))
      .where((e) => e.isNotEmpty);

  if (words.isEmpty) {
    return 'Waiting';
  }

  return words
      .map((word) {
        final lower = word.toLowerCase();
        return '${lower[0].toUpperCase()}${lower.substring(1)}';
      })
      .join(' ');
}

String _timeAgo(DateTime value) {
  if (value.millisecondsSinceEpoch == 0) {
    return 'Today';
  }

  final difference = DateTime.now().difference(value.toLocal());

  if (difference.inMinutes < 1) {
    return 'Now';
  }

  if (difference.inHours < 1) {
    return '${difference.inMinutes}m ago';
  }

  if (difference.inDays < 1) {
    return '${difference.inHours}h ago';
  }

  if (difference.inDays == 1) {
    return 'Yesterday';
  }

  return '${difference.inDays}d ago';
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
    case 'P5':
      return const Color(0xFF2563EB);
    default:
      return DashboardScreen.primaryColor;
  }
}
