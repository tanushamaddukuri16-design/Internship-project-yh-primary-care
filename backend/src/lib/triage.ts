import { PriorityLevel } from "@/types/types";

// ─────────────────────────────────────────────
// Case type → base priority level
// Derived from Yashoda Hospitals triage charts
// ─────────────────────────────────────────────

const CASE_TYPE_PRIORITY: Record<string, PriorityLevel> = {
  // P1 — Immediate / Imminent Life Threat
  cardiac_arrest: "P1",
  severe_lv_dysfunction: "P1",
  acs_stemi: "P1",
  cardiogenic_shock: "P1",
  arrhythmia_critical: "P1",
  syncope_low_gcs: "P1",
  respiratory_arrest: "P1",
  shortness_of_breath_grade4: "P1",
  spo2_below_90: "P1",
  rr_below_10: "P1",
  hyperventilation: "P1",
  type2_respiratory_failure: "P1",
  anaphylaxis: "P1",
  foreign_body_airway: "P1",
  stridor: "P1",
  apnoeic_spells: "P1",
  croup_bronchiolitis: "P1",
  polytrauma: "P1",
  amputation: "P1",
  chest_trauma_penetrating: "P1",
  head_injury_gcs_below_9: "P1",
  major_trauma_team: "P1",
  severe_trauma_fracture: "P1",
  class_3_4_haemorrhagic_shock: "P1",
  gcs_below_9: "P1",
  status_epilepticus: "P1",
  unresponsive_hypoventilated: "P1",
  floppy_child: "P1",
  suspected_ich: "P1",
  stroke_thrombolysis: "P1",
  acute_confusion: "P1",
  decompensated_cld: "P1",
  massive_haematemesis: "P1",
  massive_pr_bleed: "P1",
  anal_rectal_trauma: "P1",
  perforation_volvulus: "P1",
  pph: "P1",
  sexual_assault: "P1",
  labour_membranes_rupture: "P1",
  ectopic_ruptured: "P1",
  pre_eclampsia_eclampsia: "P1",
  any_fracture_severe_pain: "P1",
  fractures_nv_compromise: "P1",
  grade_3_4_open_fractures: "P1",
  substance_misuse_intoxication: "P1",
  substance_withdrawal: "P1",
  sedative_toxic_ingestion: "P1",
  overdose_ingestion: "P1",
  snake_bite: "P1",
  violent_homicidal: "P1",
  dangerous_aggression: "P1",
  requires_restraint: "P1",
  acid_alkali_eye_splash: "P1",
  eye_trauma_p1: "P1",
  epistaxis_p1: "P1",
  csf_rhinorrhea: "P1",
  neck_trauma: "P1",
  post_tonsillectomy_bleed: "P1",
  tracheostomy_displacement: "P1",
  frank_haematuria_shock: "P1",
  torsion: "P1",
  urinary_retention_p1: "P1",
  genital_trauma: "P1",
  severe_pain_pe_aaa: "P1",
  hyperglycaemia_grbs_above_288: "P1",
  hypoglycaemia_grbs_below_54: "P1",
  suspected_meningococcemia: "P1",
  tens_stevens_johnson: "P1",
  cellulitis_necrotising: "P1",
  burns_tbsa_above_20: "P1",
  burns_face_neck_chest: "P1",
  electrical_burns: "P1",
  inhalation_injury: "P1",

  // P2 — Potential Life/Limb Threat (< 15 mins)
  nstemi_ecg_changes: "P2",
  new_arrhythmia: "P2",
  moderate_lv_dysfunction: "P2",
  pulmonary_edema: "P2",
  haemoptysis: "P2",
  o2_sat_90_95: "P2",
  chest_pain_non_cardiac: "P2",
  temporal_arteritis: "P2",
  severe_headache: "P2",
  hydrocephalus: "P2",
  pseudo_seizure: "P2",
  gcs_9_13: "P2",
  stroke_no_thrombolysis: "P2",
  vomiting_diarrhoea_moderate_dehydration: "P2",
  mild_haematemesis: "P2",
  rectal_bleeding: "P2",
  cld_mild_encephalopathy: "P2",
  abdominal_pain_feeding_difficulty: "P2",
  abdominal_pain_above_65: "P2",
  suspected_ectopic_unruptured: "P2",
  threatened_miscarriage: "P2",
  hyperemesis: "P2",
  stable_polytrauma: "P2",
  deformity: "P2",
  severe_laceration_bleeding: "P2",
  crushed_limb: "P2",
  class_1_2_haemorrhagic_shock: "P2",
  trauma_high_risk: "P2",
  gr_1_2_open_compound_fractures: "P2",
  joint_dislocations: "P2",
  displaced_fractures: "P2",
  urinary_retention_p2: "P2",
  oliguria: "P2",
  visual_disturbance: "P2",
  eye_trauma_bleed: "P2",
  acute_blindness: "P2",
  headache_photophobia: "P2",
  diplopia: "P2",
  retroorbital_haematoma: "P2",
  ear_injury_avulsion: "P2",
  foreign_body_nose: "P2",
  nasal_trauma_epistaxis: "P2",
  tracheostomy_blocked: "P2",
  grade_2_3_cellulitis: "P2",
  very_distressed: "P2",
  ongoing_self_harm_risk: "P2",
  psychotic_thought_disordered: "P2",
  agitated_withdrawn: "P2",
  potentially_aggressive: "P2",
  anxiety_situational_crisis: "P2",
  severe_anaemia: "P2",
  high_fever_tcp: "P2",
  displaced_peg_tube: "P2",

  // P3 — Potential Life/Limb Threat Complex (< 30 mins)
  oedema_generalised: "P3",
  generalised_weakness: "P3",
  cough_congestion: "P3",
  urti_lrti: "P3",
  vomiting_mild_dehydration: "P3",
  dysphagia: "P3",
  anorexia_constipation: "P3",
  uncomplicated_cld: "P3",
  non_specific_abdominal_pain: "P3",
  bite_sting: "P3",
  pruritus: "P3",
  lumps_bumps_callouses: "P3",
  swollen_hot_joint: "P3",
  soft_tissue_injuries: "P3",
  menstrual_problems: "P3",
  afi_uncomplicated: "P3",
  eye_problem_normal_vision: "P3",
  red_eye_discharge: "P3",
  chest_wall_abrasion: "P3",
  minor_head_injury_no_loc: "P3",
  gcs_13_15: "P3",
  sprained_ankle: "P3",
  possible_fracture: "P3",
  uncomplicated_laceration: "P3",
  tight_cast_no_nv: "P3",
  non_accidental_injury: "P3",
  minor_lacerations: "P3",
  green_stick_fractures: "P3",
  needle_stick_injury: "P3",
  fb_ear: "P3",
  earache: "P3",
  loss_of_hearing_tinnitus: "P3",
  nose_congestion_hay_fever: "P3",
  sore_throat: "P3",
  facial_pain: "P3",
  dental_gum_problems: "P3",
  dysphagia_p3: "P3",
  minor_symptoms_existing_illness: "P3",
  minor_symptoms_low_risk: "P3",
  immunisation_imaging_only: "P3",
  transient_ischaemic_attack: "P3",
  prescription_request: "P3",
  child_abuse_suspected: "P3",
  ring_removal: "P3",
  vertigo_viral: "P3",
  hallucinations_delusions: "P3",
  uti: "P3",
  penile_swelling: "P3",
  uncomplicated_renal_colic: "P3",
  uncomplicated_biliary_colic: "P3",
  fb_eye: "P3",
  concern_patient_welfare: "P3",
  blood_body_fluid_exposure: "P3",
  minor_complaints: "P3",
  ed_referral_post_procedure: "P3",

  // P4 — Requires Ix/Tx (> 60 mins)
  wound_dressing_change: "P4",
  injections_im_iv: "P4",
  grbs_check: "P4",
  nebulisation: "P4",
  blood_samples: "P4",
  abg_samples: "P4",
  ecg_investigation: "P4",
  ed_referral_monitoring: "P4",

  // P5 — Non-urgent / Minor
  minor_complaint: "P5",
  follow_up: "P5",
  prescription_only: "P5",
  other: "P5",
};

// ─────────────────────────────────────────────
// AVPU → priority floor
// ─────────────────────────────────────────────
function avpuPriority(avpu: string): PriorityLevel | null {
  if (avpu === "U" || avpu === "P") return "P1";
  if (avpu === "V") return "P2";
  return null; // Alert — no floor from AVPU alone
}

// ─────────────────────────────────────────────
// Vitals scoring (NEWS2-style escalation only)
// Vitals can ESCALATE but not override case type
// ─────────────────────────────────────────────
type ScoreEntry = {
  label: string;
  value: number;
  score: number;
  reason: string;
};

function scoreRespiratoryRate(value: number): ScoreEntry {
  if (value <= 8) return entry("Respiratory rate", value, 3, "≤8 /min");
  if (value <= 11) return entry("Respiratory rate", value, 1, "9–11 /min");
  if (value <= 20) return entry("Respiratory rate", value, 0, "normal");
  if (value <= 24) return entry("Respiratory rate", value, 2, "21–24 /min");
  return entry("Respiratory rate", value, 3, "≥25 /min");
}

function scoreSpo2(value: number): ScoreEntry {
  if (value <= 91) return entry("SpO₂", value, 3, "≤91%");
  if (value <= 93) return entry("SpO₂", value, 2, "92–93%");
  if (value <= 95) return entry("SpO₂", value, 1, "94–95%");
  return entry("SpO₂", value, 0, "normal");
}

function scoreSystolicBp(value: number): ScoreEntry {
  if (value <= 90) return entry("Systolic BP", value, 3, "≤90 mmHg");
  if (value <= 100) return entry("Systolic BP", value, 2, "91–100 mmHg");
  if (value <= 110) return entry("Systolic BP", value, 1, "101–110 mmHg");
  if (value <= 219) return entry("Systolic BP", value, 0, "normal");
  return entry("Systolic BP", value, 3, "≥220 mmHg");
}

function scoreHeartRate(value: number): ScoreEntry {
  if (value <= 40) return entry("Heart rate", value, 3, "≤40 bpm");
  if (value <= 50) return entry("Heart rate", value, 1, "41–50 bpm");
  if (value <= 90) return entry("Heart rate", value, 0, "normal");
  if (value <= 110) return entry("Heart rate", value, 1, "91–110 bpm");
  if (value <= 130) return entry("Heart rate", value, 2, "111–130 bpm");
  return entry("Heart rate", value, 3, "≥131 bpm");
}

function scoreGcs(value: number): ScoreEntry {
  if (value >= 15) return entry("GCS", value, 0, "alert");
  if (value >= 9) return entry("GCS", value, 2, "9–14");
  return entry("GCS", value, 3, "≤8");
}

function scoreTemperature(value: number): ScoreEntry {
  if (value <= 35) return entry("Temperature", value, 3, "≤35.0°C");
  if (value <= 36) return entry("Temperature", value, 1, "35.1–36.0°C");
  if (value <= 38) return entry("Temperature", value, 0, "normal");
  if (value <= 39) return entry("Temperature", value, 1, "38.1–39.0°C");
  return entry("Temperature", value, 2, "≥39.1°C");
}

function entry(label: string, value: number, score: number, reason: string): ScoreEntry {
  return { label, value, score, reason };
}

// Priority numeric value for comparison (lower = more urgent)
function priorityNum(p: PriorityLevel): number {
  return parseInt(p.replace("P", ""));
}

function highestPriority(a: PriorityLevel, b: PriorityLevel): PriorityLevel {
  return priorityNum(a) <= priorityNum(b) ? a : b;
}

function vitalsPriority(score: number, highestSingle: number, gcs: number): PriorityLevel {
  if (gcs <= 8 || score >= 7) return "P1";
  if (score >= 5 || highestSingle === 3) return "P2";
  if (score > 0) return "P3";
  if (score === 0 && gcs >= 15) return "P4";
  return "P5";
}

// ─────────────────────────────────────────────
// Main export
// ─────────────────────────────────────────────
export function calculatePriority(data: {
  systolicBp: number;
  spo2: number;
  heartRate: number;
  gcs: number;
  respiratoryRate: number;
  temperature: number;
  caseType?: string | null;
  avpu?: string | null;
  caseTypeCustom?: string | null;
}) {
  const flags: string[] = [];

  // 1. Start from case type base priority
  let priority: PriorityLevel = "P5";
  let prioritySource = "vitals";

  if (data.caseType && data.caseType !== "other" && CASE_TYPE_PRIORITY[data.caseType]) {
    priority = CASE_TYPE_PRIORITY[data.caseType];
    prioritySource = "case_type";
    flags.push(`Case type: ${data.caseType.replace(/_/g, " ")}`);
  }

  // 2. Apply AVPU floor
  if (data.avpu) {
    const avpuFloor = avpuPriority(data.avpu);
    if (avpuFloor) {
      const merged = highestPriority(priority, avpuFloor);
      if (merged !== priority) {
        priority = merged;
        prioritySource = prioritySource === "case_type" ? "combined" : "avpu";
      }
      const avpuLabels: Record<string, string> = {
        A: "Alert",
        V: "Responds to voice",
        P: "Responds to pain",
        U: "Unresponsive",
      };
      flags.push(`Consciousness: ${avpuLabels[data.avpu] ?? data.avpu}`);
    }
  }

  // 3. Score vitals and escalate if worse
  const entries = [
    scoreRespiratoryRate(data.respiratoryRate),
    scoreSpo2(data.spo2),
    scoreSystolicBp(data.systolicBp),
    scoreHeartRate(data.heartRate),
    scoreGcs(data.gcs),
    scoreTemperature(data.temperature),
  ];

  const score = entries.reduce((total, e) => total + e.score, 0);
  const highestSingle = Math.max(...entries.map((e) => e.score));
  const abnormalFindings = entries
    .filter((e) => e.score > 0)
    .map((e) => `${e.label} ${e.value} (${e.reason})`);

  const vitalsLevel = vitalsPriority(score, highestSingle, data.gcs);
  const finalPriority = highestPriority(priority, vitalsLevel);

  if (finalPriority !== priority) {
    prioritySource = prioritySource === "P5" ? "vitals" : "combined";
  }

  if (abnormalFindings.length > 0) {
    flags.push(...abnormalFindings);
  }

  // 4. Build reason string
  const priorityLabels: Record<PriorityLevel, string> = {
    P1: "Immediate — life-threatening",
    P2: "Urgent — potential life/limb threat",
    P3: "Semi-urgent — needs investigation",
    P4: "Routine — requires Ix/Tx",
    P5: "Non-urgent — minor complaint",
  };

  const caseLabel = data.caseType === "other" && data.caseTypeCustom
    ? `Manual entry: ${data.caseTypeCustom}`
    : data.caseType
    ? data.caseType.replace(/_/g, " ")
    : null;

  const reasonParts = [
    priorityLabels[finalPriority],
    caseLabel ? `Case: ${caseLabel}` : null,
    `NEWS2 score ${score}`,
    flags.length > 0 ? `Findings: ${flags.join(", ")}` : null,
  ].filter(Boolean);

  return {
    priority: finalPriority,
    score,
    reason: reasonParts.join(". "),
    prioritySource,
    flags,
  };
}
