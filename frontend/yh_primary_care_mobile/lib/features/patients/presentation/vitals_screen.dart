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

// ─────────────────────────────────────────────
// Case type data — full Yashoda triage categories
// ─────────────────────────────────────────────

class _CaseGroup {
  final String label;
  final List<_CaseOption> options;
  const _CaseGroup({required this.label, required this.options});
}

class _CaseOption {
  final String value;
  final String label;
  const _CaseOption(this.value, this.label);
}

const _caseGroups = [
  _CaseGroup(label: 'P1 — Immediate / Life Threat', options: [
    _CaseOption('cardiac_arrest', 'Cardiac arrest'),
    _CaseOption('acs_stemi', 'ACS / STEMI for thrombolysis'),
    _CaseOption('cardiogenic_shock', 'Cardiogenic shock'),
    _CaseOption('arrhythmia_critical', 'Arrhythmia — critical (HR >150)'),
    _CaseOption('syncope_low_gcs', 'Syncope / pre-syncope (GCS <9)'),
    _CaseOption('severe_lv_dysfunction', 'Severe LV dysfunction'),
    _CaseOption('respiratory_arrest', 'Respiratory arrest'),
    _CaseOption('shortness_of_breath_grade4', 'Shortness of breath — Grade 4'),
    _CaseOption('spo2_below_90', 'SpO2 < 90%'),
    _CaseOption('type2_respiratory_failure', 'Type 2 Respiratory failure'),
    _CaseOption('anaphylaxis', 'Anaphylaxis'),
    _CaseOption('foreign_body_airway', 'Foreign body — airway'),
    _CaseOption('stridor', 'Stridor / drooling'),
    _CaseOption('croup_bronchiolitis', 'Croup / Bronchiolitis'),
    _CaseOption('polytrauma', 'Polytrauma > 2 system'),
    _CaseOption('amputation', 'Amputation of limbs'),
    _CaseOption('chest_trauma_penetrating', 'Chest trauma — penetrating'),
    _CaseOption('head_injury_gcs_below_9', 'Head injury with GCS < 9'),
    _CaseOption('class_3_4_haemorrhagic_shock', 'Class 3 & 4 haemorrhagic shock'),
    _CaseOption('major_trauma_team', 'Major trauma — team activation'),
    _CaseOption('gcs_below_9', 'GCS < 9'),
    _CaseOption('status_epilepticus', 'Status epilepticus / ongoing seizure'),
    _CaseOption('stroke_thrombolysis', 'Stroke for thrombolysis'),
    _CaseOption('acute_confusion', 'Acute confusion'),
    _CaseOption('suspected_ich', 'Suspected / proven ICH'),
    _CaseOption('decompensated_cld', 'Decompensated CLD'),
    _CaseOption('massive_haematemesis', 'Massive haematemesis'),
    _CaseOption('perforation_volvulus', 'Perforation / Volvulus / solid organ rupture'),
    _CaseOption('pph', 'PPH'),
    _CaseOption('ectopic_ruptured', 'Ectopic pregnancy — ruptured'),
    _CaseOption('pre_eclampsia_eclampsia', 'Pre-eclampsia / Eclampsia'),
    _CaseOption('any_fracture_severe_pain', 'Fracture with severe pain'),
    _CaseOption('fractures_nv_compromise', 'Fractures with NV compromise'),
    _CaseOption('grade_3_4_open_fractures', 'Grade 3 & 4 open fractures'),
    _CaseOption('substance_misuse_intoxication', 'Substance misuse / intoxication'),
    _CaseOption('overdose_ingestion', 'Overdose ingestion'),
    _CaseOption('snake_bite', 'Snake bite'),
    _CaseOption('violent_homicidal', 'Violent / homicidal behaviour'),
    _CaseOption('acid_alkali_eye_splash', 'Acid / Alkali splash to eye'),
    _CaseOption('burns_tbsa_above_20', 'Burns TBSA > 20%'),
    _CaseOption('burns_face_neck_chest', 'Burns — face / neck / chest'),
    _CaseOption('electrical_burns', 'Electrical burns'),
    _CaseOption('inhalation_injury', 'Inhalation injury'),
    _CaseOption('hyperglycaemia_grbs_above_288', 'Hyperglycaemia GRBS > 288'),
    _CaseOption('hypoglycaemia_grbs_below_54', 'Hypoglycaemia GRBS < 54'),
    _CaseOption('tens_stevens_johnson', 'TENS / Stevens Johnson Syndrome'),
    _CaseOption('cellulitis_necrotising', 'Cellulitis with necrotising fasciitis'),
  ]),
  _CaseGroup(label: 'P2 — Urgent (< 15 mins)', options: [
    _CaseOption('nstemi_ecg_changes', 'NSTEMI / ECG changes'),
    _CaseOption('new_arrhythmia', 'New arrhythmia (FVR > 100)'),
    _CaseOption('moderate_lv_dysfunction', 'Moderate LV dysfunction'),
    _CaseOption('pulmonary_edema', 'Undifferentiated pulmonary oedema'),
    _CaseOption('haemoptysis', 'Haemoptysis'),
    _CaseOption('o2_sat_90_95', 'O2 Sat 90–95%'),
    _CaseOption('chest_pain_non_cardiac', 'Chest pain — likely non-cardiac'),
    _CaseOption('severe_headache', 'Severe headache'),
    _CaseOption('temporal_arteritis', 'Temporal arteritis'),
    _CaseOption('gcs_9_13', 'GCS 9–13'),
    _CaseOption('stroke_no_thrombolysis', 'Stroke — not for thrombolysis'),
    _CaseOption('vomiting_diarrhoea_moderate_dehydration', 'Vomiting / diarrhoea with moderate dehydration'),
    _CaseOption('mild_haematemesis', 'Mild haematemesis'),
    _CaseOption('rectal_bleeding', 'Rectal bleeding'),
    _CaseOption('abdominal_pain_above_65', 'Abdominal pain — age > 65 yrs'),
    _CaseOption('suspected_ectopic_unruptured', 'Suspected ectopic — unruptured'),
    _CaseOption('threatened_miscarriage', 'Threatened miscarriage'),
    _CaseOption('hyperemesis', 'Hyperemesis'),
    _CaseOption('stable_polytrauma', 'Stable polytrauma'),
    _CaseOption('severe_laceration_bleeding', 'Severe laceration with bleeding'),
    _CaseOption('crushed_limb', 'Crushed limb'),
    _CaseOption('class_1_2_haemorrhagic_shock', 'Class 1 & 2 haemorrhagic shock'),
    _CaseOption('gr_1_2_open_compound_fractures', 'Gr 1 & 2 open / compound fractures'),
    _CaseOption('joint_dislocations', 'Joint dislocations'),
    _CaseOption('urinary_retention_p2', 'Urinary retention'),
    _CaseOption('oliguria', 'Oliguria'),
    _CaseOption('visual_disturbance', 'Visual disturbance'),
    _CaseOption('acute_blindness', 'Acute blindness'),
    _CaseOption('retroorbital_haematoma', 'Retroorbital haematoma'),
    _CaseOption('ear_injury_avulsion', 'Ear injury — avulsion'),
    _CaseOption('foreign_body_nose', 'Foreign body nose'),
    _CaseOption('nasal_trauma_epistaxis', 'Nasal trauma with epistaxis'),
    _CaseOption('tracheostomy_blocked', 'Tracheostomy — blocked / secretions'),
    _CaseOption('grade_2_3_cellulitis', 'Grade 2 & 3 cellulitis'),
    _CaseOption('very_distressed', 'Very distressed'),
    _CaseOption('psychotic_thought_disordered', 'Psychotic / thought disordered'),
    _CaseOption('potentially_aggressive', 'Potentially aggressive'),
    _CaseOption('anxiety_situational_crisis', 'Anxiety / situational crisis'),
    _CaseOption('severe_anaemia', 'Severe anaemia'),
    _CaseOption('high_fever_tcp', 'High fever with TCP'),
  ]),
  _CaseGroup(label: 'P3 — Semi-urgent (< 30 mins)', options: [
    _CaseOption('oedema_generalised', 'Oedema — generalised'),
    _CaseOption('generalised_weakness', 'Generalised weakness'),
    _CaseOption('cough_congestion', 'Cough / congestion'),
    _CaseOption('urti_lrti', 'URTI / mild LRTI'),
    _CaseOption('vomiting_mild_dehydration', 'Vomiting / diarrhoea — mild dehydration'),
    _CaseOption('anorexia_constipation', 'Anorexia / constipation'),
    _CaseOption('non_specific_abdominal_pain', 'Non-specific abdominal pain'),
    _CaseOption('bite_sting', 'Bite / sting'),
    _CaseOption('pruritus', 'Pruritus'),
    _CaseOption('swollen_hot_joint', 'Swollen "Hot" joint'),
    _CaseOption('soft_tissue_injuries', 'Soft tissue injuries'),
    _CaseOption('menstrual_problems', 'Menstrual problems'),
    _CaseOption('minor_head_injury_no_loc', 'Minor head injury — no LOC'),
    _CaseOption('gcs_13_15', 'GCS 13–15'),
    _CaseOption('sprained_ankle', 'Sprained ankle'),
    _CaseOption('possible_fracture', 'Possible fracture'),
    _CaseOption('uncomplicated_laceration', 'Uncomplicated laceration'),
    _CaseOption('minor_lacerations', 'Minor lacerations / small abrasions'),
    _CaseOption('needle_stick_injury', 'Needle stick injury'),
    _CaseOption('fb_ear', 'FB ear / discharge'),
    _CaseOption('earache', 'Earache'),
    _CaseOption('sore_throat', 'Sore throat'),
    _CaseOption('facial_pain', 'Facial pain'),
    _CaseOption('dental_gum_problems', 'Dental / gum problems'),
    _CaseOption('transient_ischaemic_attack', 'Transient ischaemic attack'),
    _CaseOption('uti', 'UTI'),
    _CaseOption('uncomplicated_renal_colic', 'Uncomplicated renal colic'),
    _CaseOption('uncomplicated_biliary_colic', 'Uncomplicated biliary colic'),
    _CaseOption('fb_eye', 'FB eye'),
    _CaseOption('minor_complaints', 'Minor complaints (others)'),
  ]),
  _CaseGroup(label: 'P4 — Routine (> 60 mins)', options: [
    _CaseOption('wound_dressing_change', 'Wound check / dressing change'),
    _CaseOption('injections_im_iv', 'Injections IM / IV infusion'),
    _CaseOption('grbs_check', 'GRBS check'),
    _CaseOption('nebulisation', 'Nebulisation'),
    _CaseOption('blood_samples', 'Blood samples / ABG'),
    _CaseOption('ecg_investigation', 'ECG / other investigations'),
    _CaseOption('ed_referral_monitoring', 'ED referral for monitoring'),
  ]),
  _CaseGroup(label: 'P5 — Non-urgent / Minor', options: [
    _CaseOption('minor_complaint', 'Minor complaint'),
    _CaseOption('follow_up', 'Follow-up visit'),
    _CaseOption('prescription_only', 'Prescription / medication request only'),
  ]),
  _CaseGroup(label: 'Other', options: [
    _CaseOption('other', 'Other / Manual entry'),
  ]),
];

// ─────────────────────────────────────────────
// Screen
// ─────────────────────────────────────────────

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
  final _caseTypeCustomController = TextEditingController();

  String? _selectedCaseType;
  String _selectedAvpu = 'A';
  String? _livePreviewPriority;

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
    _caseTypeCustomController.dispose();
    super.dispose();
  }

  // Live preview: derive priority from case type + AVPU without hitting backend
  void _updateLivePreview() {
    String? preview;

    if (_selectedCaseType != null && _selectedCaseType != 'other') {
      // Find which group it's in — group label starts with P1/P2/P3/P4/P5
      for (final group in _caseGroups) {
        for (final opt in group.options) {
          if (opt.value == _selectedCaseType) {
            if (group.label.startsWith('P1')) preview = 'P1';
            else if (group.label.startsWith('P2')) preview = 'P2';
            else if (group.label.startsWith('P3')) preview = 'P3';
            else if (group.label.startsWith('P4')) preview = 'P4';
            else preview = 'P5';
          }
        }
      }
    }

    // AVPU can escalate
    if (_selectedAvpu == 'U' || _selectedAvpu == 'P') {
      if (preview == null || _priorityNum(preview) > 1) preview = 'P1';
    } else if (_selectedAvpu == 'V') {
      if (preview == null || _priorityNum(preview) > 2) preview = 'P2';
    }

    setState(() {
      _livePreviewPriority = preview;
    });
  }

  int _priorityNum(String p) => int.tryParse(p.replaceAll('P', '')) ?? 5;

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

                  // ── Case Type ──────────────────────────────
                  const _SectionTitle("Case Type"),
                  const SizedBox(height: 12),
                  _CaseTypeDropdown(
                    value: _selectedCaseType,
                    onChanged: (val) {
                      setState(() => _selectedCaseType = val);
                      _updateLivePreview();
                    },
                  ),

                  // Custom entry when "Other" selected
                  if (_selectedCaseType == 'other') ...[
                    const SizedBox(height: 16),
                    AppTextField(
                      label: "Describe the case",
                      hintText: "e.g. fall from height, dog bite...",
                      controller: _caseTypeCustomController,
                    ),
                  ],

                  const SizedBox(height: 24),

                  // ── Consciousness (AVPU) ───────────────────
                  const _SectionTitle("Consciousness (AVPU)"),
                  const SizedBox(height: 12),
                  _AvpuSelector(
                    value: _selectedAvpu,
                    onChanged: (val) {
                      setState(() => _selectedAvpu = val);
                      _updateLivePreview();
                    },
                  ),

                  const SizedBox(height: 24),

                  // ── Live priority preview ──────────────────
                  if (_livePreviewPriority != null) ...[
                    _LivePriorityBanner(priority: _livePreviewPriority!),
                    const SizedBox(height: 24),
                  ],

                  // ── Vitals ─────────────────────────────────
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
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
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
    if (_isSubmitting) return;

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

    final respiratoryRate = _readInt('respiratory rate', _respiratoryRateController);
    if (respiratoryRate == null) return;

    final gcs = _readInt('GCS', _gcsController, min: 3, max: 15);
    if (gcs == null) return;

    setState(() => _isSubmitting = true);

    try {
      final session = ref.read(authControllerProvider).valueOrNull;
      if (session == null) throw Exception('Sign in before recording vitals.');

      final result = await ref.read(patientServiceProvider).submitVitals(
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
            caseType: _selectedCaseType,
            avpu: _selectedAvpu,
            caseTypeCustom: _selectedCaseType == 'other'
                ? _caseTypeCustomController.text.trim()
                : null,
          );

      ref.invalidate(patientDetailsProvider(patientId));
      ref.invalidate(patientsProvider);
      ref.invalidate(dashboardProvider);

      if (!mounted) return;

      final viewDetails = await _showTriageDialog(result);
      _clearForm();

      if (!mounted) return;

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
      if (!mounted) return;
      _showMessage(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  int? _readInt(String label, TextEditingController controller,
      {int min = 1, int? max}) {
    final value = int.tryParse(controller.text.trim());
    if (value == null || value < min || (max != null && value > max)) {
      final range = max == null ? 'at least $min' : 'between $min and $max';
      _showMessage('Enter a valid $label ($range).');
      return null;
    }
    return value;
  }

  double? _readDouble(String label, TextEditingController controller,
      {double min = 0}) {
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
            Text('Score ${result.score}',
                style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(
              result.reason.isEmpty ? 'Vitals saved.' : result.reason,
              textAlign: TextAlign.center,
            ),
            if (result.flags.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: result.flags
                    .map((f) => Chip(
                          label: Text(f,
                              style: const TextStyle(fontSize: 11)),
                          backgroundColor: priorityColor.withOpacity(0.1),
                          side: BorderSide(
                              color: priorityColor.withOpacity(0.3)),
                          padding: EdgeInsets.zero,
                          visualDensity: VisualDensity.compact,
                        ))
                    .toList(),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Close"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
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
    _caseTypeCustomController.clear();
    setState(() {
      _selectedCaseType = null;
      _selectedAvpu = 'A';
      _livePreviewPriority = null;
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

// ─────────────────────────────────────────────
// Case type dropdown widget
// ─────────────────────────────────────────────

class _CaseTypeDropdown extends StatelessWidget {
  final String? value;
  final ValueChanged<String?> onChanged;

  const _CaseTypeDropdown({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
        color: Colors.grey.shade50,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          hint: const Text("Select case type…"),
          items: [
            for (final group in _caseGroups) ...[
              // Group header (disabled)
              DropdownMenuItem<String>(
                enabled: false,
                value: '__header_${group.label}',
                child: Text(
                  group.label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.grey.shade500,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              for (final opt in group.options)
                DropdownMenuItem<String>(
                  value: opt.value,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Text(opt.label, style: const TextStyle(fontSize: 14)),
                  ),
                ),
            ],
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// AVPU selector widget
// ─────────────────────────────────────────────

class _AvpuSelector extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;

  const _AvpuSelector({required this.value, required this.onChanged});

  static const _options = [
    ('A', 'Alert', Colors.green),
    ('V', 'Voice', Colors.orange),
    ('P', 'Pain', Colors.deepOrange),
    ('U', 'Unresponsive', Colors.red),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: _options.map((opt) {
        final isSelected = value == opt.$1;
        return Expanded(
          child: GestureDetector(
            onTap: () => onChanged(opt.$1),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? opt.$3.withOpacity(0.15) : Colors.grey.shade50,
                border: Border.all(
                  color: isSelected ? opt.$3 : Colors.grey.shade300,
                  width: isSelected ? 2 : 1,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  Text(
                    opt.$1,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: isSelected ? opt.$3 : Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    opt.$2,
                    style: TextStyle(
                      fontSize: 9,
                      color: isSelected ? opt.$3 : Colors.grey.shade500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ─────────────────────────────────────────────
// Live priority preview banner
// ─────────────────────────────────────────────

class _LivePriorityBanner extends StatelessWidget {
  final String priority;

  const _LivePriorityBanner({required this.priority});

  @override
  Widget build(BuildContext context) {
    final color = _priorityColor(priority);
    final label = _priorityLabel(priority);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        border: Border.all(color: color.withOpacity(0.4)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.flag_rounded, color: color, size: 20),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Estimated priority',
                style: TextStyle(fontSize: 11, color: color.withOpacity(0.8)),
              ),
              Text(
                '$priority — $label',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            'Final after vitals',
            style: TextStyle(fontSize: 10, color: color.withOpacity(0.6)),
          ),
        ],
      ),
    );
  }

  String _priorityLabel(String p) {
    switch (p) {
      case 'P1': return 'Immediate';
      case 'P2': return 'Urgent';
      case 'P3': return 'Semi-urgent';
      case 'P4': return 'Routine';
      default:   return 'Non-urgent';
    }
  }
}

// ─────────────────────────────────────────────
// Shared helpers
// ─────────────────────────────────────────────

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
    case 'P1': return const Color(0xFFDC2626);
    case 'P2': return const Color(0xFFF59E0B);
    case 'P3': return const Color(0xFFEAB308);
    case 'P4': return const Color(0xFF16A34A);
    default:   return const Color(0xFF8B89C1);
  }
}