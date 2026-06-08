import { z } from "zod";

export const createPatientSchema = z.object({
  firstName: z.string().min(2),
  lastName: z.string().optional(),
  age: z.number().int().positive(),
  gender: z.string(),
  phone: z.string().optional(),
});

export type CreatePatientDto = z.infer<typeof createPatientSchema>;