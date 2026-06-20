import { NextRequest, NextResponse } from "next/server";
import { supabase } from "@/lib/supabase";
import { z } from "zod";
import {
  authenticateRequest,
  authErrorResponse,
  requireAnyRole,
} from "@/lib/auth";

const overrideTriageSchema = z.object({
  priorityLevel: z.enum(["P1", "P2", "P3", "P4", "P5"]),
  overrideReason: z.string().optional(),
});

export async function PATCH(
  req: NextRequest,
  context: { params: Promise<{ id: string }> }
) {
  try {
    const authUser = authenticateRequest(req);
    requireAnyRole(
      authUser,
      ["DOCTOR", "ADMIN"],
      "Only doctors can override triage priority"
    );

    const { id: patientId } = await context.params;
    const body = await req.json();
    const parsed = overrideTriageSchema.safeParse(body);

    if (!parsed.success) {
      return NextResponse.json(
        { success: false, errors: parsed.error.flatten() },
        { status: 400 }
      );
    }

    const { priorityLevel, overrideReason } = parsed.data;

    // Find the latest triage assessment for this patient
    const { data: latestTriage, error: fetchError } = await supabase
      .from("triage_assessments")
      .select("id, assessment_reason")
      .eq("patient_id", patientId)
      .order("calculated_at", { ascending: false })
      .limit(1)
      .single();

    if (fetchError || !latestTriage) {
      return NextResponse.json(
        { success: false, message: "No triage assessment found for this patient" },
        { status: 404 }
      );
    }

    // Build updated reason string noting the doctor override
    const overrideNote = overrideReason
      ? `Doctor override to ${priorityLevel}: ${overrideReason}`
      : `Doctor override to ${priorityLevel}`;

    const updatedReason = latestTriage.assessment_reason
      ? `${latestTriage.assessment_reason}. ${overrideNote}`
      : overrideNote;

    // Update the latest triage assessment
    const { error: triageUpdateError } = await supabase
      .from("triage_assessments")
      .update({
        priority_level: priorityLevel,
        assessment_reason: updatedReason,
        priority_source: "doctor_override",
      })
      .eq("id", latestTriage.id);

    if (triageUpdateError) throw triageUpdateError;

    // Sync patient's current_priority
    const { error: patientUpdateError } = await supabase
      .from("patients")
      .update({
        current_priority: priorityLevel,
        updated_at: new Date().toISOString(),
      })
      .eq("id", patientId);

    if (patientUpdateError) throw patientUpdateError;

    return NextResponse.json({
      success: true,
      priorityLevel,
      message: `Priority updated to ${priorityLevel}`,
    });
  } catch (err) {
    const authResponse = authErrorResponse(err);
    if (authResponse) return authResponse;

    console.error(err);
    return NextResponse.json(
      { success: false, message: "Failed to update triage priority" },
      { status: 500 }
    );
  }
}
