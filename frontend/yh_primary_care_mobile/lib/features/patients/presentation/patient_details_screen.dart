class _LatestTriageCard extends ConsumerStatefulWidget {
  final TriageAssessment? triage;
  final String patientId;

  const _LatestTriageCard({
    required this.triage,
    required this.patientId,
  });

  @override
  ConsumerState<_LatestTriageCard> createState() => _LatestTriageCardState();
}

class _LatestTriageCardState extends ConsumerState<_LatestTriageCard> {
  static const _priorities = ['P1', 'P2', 'P3', 'P4', 'P5'];

  static const _priorityLabels = {
    'P1': 'P1 — Immediate',
    'P2': 'P2 — Urgent',
    'P3': 'P3 — Semi-urgent',
    'P4': 'P4 — Routine',
    'P5': 'P5 — Non-urgent',
  };

  late String _selectedPriority;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _selectedPriority = widget.triage?.priorityLevel ?? 'P4';
  }

  @override
  void didUpdateWidget(covariant _LatestTriageCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isSaving &&
        oldWidget.triage?.priorityLevel != widget.triage?.priorityLevel) {
      _selectedPriority = widget.triage?.priorityLevel ?? 'P4';
    }
  }

  @override
  Widget build(BuildContext context) {
    final latest = widget.triage;
    final currentUser = ref.watch(currentUserProvider);
    final isDoctor = (currentUser?.isDoctor ?? false) ||
        (currentUser?.isAdmin ?? false);

    if (latest == null) {
      return const _EmptyDataCard(
        icon: Icons.assignment_outlined,
        title: 'No triage assessment',
        subtitle: 'Priority will be calculated after vitals are submitted.',
      );
    }

    final color = _priorityColor(_selectedPriority);

    return _SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row: priority badge + score
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _PriorityBadge(priority: _selectedPriority, color: color),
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

          // Doctor override section
          if (isDoctor) ...[
            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 14),
            Text(
              'Override Priority',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade500,
                letterSpacing: 0.4,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: color.withOpacity(0.06),
                border: Border.all(color: color.withOpacity(0.3)),
                borderRadius: BorderRadius.circular(14),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedPriority,
                  isExpanded: true,
                  iconEnabledColor: color,
                  items: _priorities
                      .map(
                        (p) => DropdownMenuItem(
                          value: p,
                          child: Text(
                            _priorityLabels[p] ?? p,
                            style: TextStyle(
                              color: _priorityColor(p),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: _isSaving ? null : _onPriorityChanged,
                ),
              ),
            ),

            if (_isSaving) ...[
              const SizedBox(height: 10),
              const LinearProgressIndicator(),
            ],

            if (_errorMessage != null) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(Icons.info_outline,
                      color: Color(0xFFDC2626), size: 16),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(
                        color: Color(0xFFDC2626),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }

  void _onPriorityChanged(String? newPriority) {
    if (newPriority == null || newPriority == _selectedPriority) return;
    _showOverrideConfirmDialog(newPriority);
  }

  Future<void> _showOverrideConfirmDialog(String newPriority) async {
    final reasonController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Override Triage Priority'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RichText(
              text: TextSpan(
                style: DefaultTextStyle.of(context).style,
                children: [
                  const TextSpan(text: 'Change priority from '),
                  TextSpan(
                    text: _selectedPriority,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: _priorityColor(_selectedPriority),
                    ),
                  ),
                  const TextSpan(text: ' to '),
                  TextSpan(
                    text: newPriority,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: _priorityColor(newPriority),
                    ),
                  ),
                  const TextSpan(text: '?'),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              decoration: InputDecoration(
                hintText: 'Reason (optional)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _priorityColor(newPriority),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await _savePriorityOverride(
      newPriority,
      reasonController.text.trim(),
    );
    reasonController.dispose();
  }

  Future<void> _savePriorityOverride(
    String newPriority,
    String reason,
  ) async {
    final previousPriority = _selectedPriority;

    setState(() {
      _selectedPriority = newPriority;
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final session = ref.read(authControllerProvider).valueOrNull;
      if (session == null) throw Exception('Sign in to override priority.');

      await ref.read(patientServiceProvider).overrideTriage(
            token: session.token,
            patientId: widget.patientId,
            priorityLevel: newPriority,
            overrideReason: reason.isNotEmpty ? reason : null,
          );

      ref.invalidate(patientDetailsProvider(widget.patientId));
      ref.invalidate(patientsProvider);
      ref.invalidate(dashboardProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Priority updated to $newPriority'),
            backgroundColor: _priorityColor(newPriority),
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _selectedPriority = previousPriority;
        _errorMessage = error.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}