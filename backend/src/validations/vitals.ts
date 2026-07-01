import { z } from "zod";

export const createVitalsSchema = z.object({
  systolicBp: z.number().int().positive(),
  diastolicBp: z.number().int().positive(),
  heartRate: z.number().int().positive(),
  temperature: z.number().positive(),
  spo2: z.number().min(0).max(100),
  respiratoryRate: z.number().int().positive(),
  gcs: z.number().int().min(3).max(15),
  symptoms: z.string().optional(),
  // New fields for Yashoda triage protocol
  caseType: z.string().optional().nullable(),
  avpu: z.enum(["A", "V", "P", "U"]).optional().default("A"),
  caseTypeCustom: z.string().optional().nullable(),
});

export type CreateVitalsDto = z.infer<typeof createVitalsSchema>;

export const overrideTriageSchema = z.object({
  priorityLevel: z.enum(["P1", "P2", "P3", "P4", "P5"]),
  overrideReason: z.string().optional().nullable(),
});

export type OverrideTriageDto = z.infer<typeof overrideTriageSchema>;