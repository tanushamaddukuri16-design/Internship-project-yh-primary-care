import { z } from "zod";

export const staffRoleSchema = z.enum(["DOCTOR", "NURSE", "RECEPTION"]);

export const createStaffUserSchema = z.object({
  fullName: z.string().trim().min(2),
  email: z.string().trim().email(),
  password: z.string().min(8),
  role: staffRoleSchema,
});

export const updateStaffUserSchema = z
  .object({
    fullName: z.string().trim().min(2).optional(),
    email: z.string().trim().email().optional(),
    password: z.string().min(8).optional(),
    role: staffRoleSchema.optional(),
    isActive: z.boolean().optional(),
  })
  .refine((value) => Object.keys(value).length > 0, {
    message: "No update fields provided",
  });
