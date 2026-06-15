import { PriorityLevel } from "@/types/types";

type ScoreEntry = {
  label: string;
  value: number;
  score: number;
  reason: string;
};

export function calculatePriority(data: {
  systolicBp: number;
  spo2: number;
  heartRate: number;
  gcs: number;
  respiratoryRate: number;
  temperature: number;
}) {
  const entries = [
    scoreRespiratoryRate(data.respiratoryRate),
    scoreSpo2(data.spo2),
    scoreSystolicBp(data.systolicBp),
    scoreHeartRate(data.heartRate),
    scoreConsciousness(data.gcs),
    scoreTemperature(data.temperature),
  ];

  const score = entries.reduce((total, entry) => total + entry.score, 0);
  const highestSingleScore = Math.max(...entries.map((entry) => entry.score));
  const abnormalFindings = entries
    .filter((entry) => entry.score > 0)
    .map((entry) => `${entry.label} ${entry.value} (${entry.reason})`);

  let priority: PriorityLevel;
  let summary: string;

  if (data.gcs <= 8 || score >= 7) {
    priority = "P1";
    summary = "High-risk observations requiring emergency review";
  } else if (score >= 5 || highestSingleScore === 3) {
    priority = "P2";
    summary = "Urgent observation trigger requiring doctor review";
  } else if (score > 0) {
    priority = "P3";
    summary = "Moderate observation abnormality";
  } else if (score === 0 && data.gcs >= 15) {
    priority = "P4";
    summary = "Stable observations";
  } else {
    priority = "P5";
    summary = "Non-urgent — minor complaint, no abnormal vitals detected";
  }

  return {
    priority,
    score,
    reason:
      abnormalFindings.length === 0
        ? `${summary}. NEWS2-style score ${score}.`
        : `${summary}. NEWS2-style score ${score}. Findings: ${abnormalFindings.join(", ")}.`,
  };
}

function scoreRespiratoryRate(value: number): ScoreEntry {
  if (value <= 8) return entry("Respiratory rate", value, 3, "8 or lower");
  if (value <= 11) return entry("Respiratory rate", value, 1, "9-11");
  if (value <= 20) return entry("Respiratory rate", value, 0, "normal");
  if (value <= 24) return entry("Respiratory rate", value, 2, "21-24");
  return entry("Respiratory rate", value, 3, "25 or higher");
}

function scoreSpo2(value: number): ScoreEntry {
  if (value <= 91) return entry("SpO2", value, 3, "91% or lower");
  if (value <= 93) return entry("SpO2", value, 2, "92-93%");
  if (value <= 95) return entry("SpO2", value, 1, "94-95%");
  return entry("SpO2", value, 0, "normal");
}

function scoreSystolicBp(value: number): ScoreEntry {
  if (value <= 90) return entry("Systolic BP", value, 3, "90 or lower");
  if (value <= 100) return entry("Systolic BP", value, 2, "91-100");
  if (value <= 110) return entry("Systolic BP", value, 1, "101-110");
  if (value <= 219) return entry("Systolic BP", value, 0, "normal");
  return entry("Systolic BP", value, 3, "220 or higher");
}

function scoreHeartRate(value: number): ScoreEntry {
  if (value <= 40) return entry("Heart rate", value, 3, "40 or lower");
  if (value <= 50) return entry("Heart rate", value, 1, "41-50");
  if (value <= 90) return entry("Heart rate", value, 0, "normal");
  if (value <= 110) return entry("Heart rate", value, 1, "91-110");
  if (value <= 130) return entry("Heart rate", value, 2, "111-130");
  return entry("Heart rate", value, 3, "131 or higher");
}

function scoreConsciousness(value: number): ScoreEntry {
  if (value >= 15) return entry("GCS", value, 0, "alert");
  return entry("GCS", value, 3, "below 15");
}

function scoreTemperature(value: number): ScoreEntry {
  if (value <= 35) return entry("Temperature", value, 3, "35.0 C or lower");
  if (value <= 36) return entry("Temperature", value, 1, "35.1-36.0 C");
  if (value <= 38) return entry("Temperature", value, 0, "normal");
  if (value <= 39) return entry("Temperature", value, 1, "38.1-39.0 C");
  return entry("Temperature", value, 2, "39.1 C or higher");
}

function entry(
  label: string,
  value: number,
  score: number,
  reason: string
): ScoreEntry {
  return {
    label,
    value,
    score,
    reason,
  };
}
