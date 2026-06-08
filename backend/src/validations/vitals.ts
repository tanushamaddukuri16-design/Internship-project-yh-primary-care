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
});

export type CreateVitalsDto =
  z.infer<typeof createVitalsSchema>;