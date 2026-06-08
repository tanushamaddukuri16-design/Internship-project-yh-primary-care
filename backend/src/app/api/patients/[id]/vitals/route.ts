import { NextRequest, NextResponse } from "next/server";
import { supabase } from "@/lib/supabase";
import { createVitalsSchema } from "@/validations/vitals";
import { calculatePriority } from "@/lib/triage";
import {
  authenticateRequest,
  authErrorResponse,
  requireAnyRole,
} from "@/lib/auth";

export async function POST(
  req: NextRequest,
  context: {
    params: Promise<{ id: string }>;
  }
) {
  try {
    const authUser = authenticateRequest(req);
    requireAnyRole(
      authUser,
      ["NURSE", "ADMIN"],
      "Only nurses can record vitals"
    );

    const { id } = await context.params;

    const body = await req.json();

    const parsed = createVitalsSchema.safeParse(body);

    if (!parsed.success) {
      return NextResponse.json(
        {
          success: false,
          errors: parsed.error.flatten(),
        },
        { status: 400 }
      );
    }

    const vitals = parsed.data;

    const { data: vitalRecord, error } = await supabase
      .from("vital_signs")
      .insert({
        patient_id: id,
        systolic_bp: vitals.systolicBp,
        diastolic_bp: vitals.diastolicBp,
        heart_rate: vitals.heartRate,
        temperature: vitals.temperature,
        spo2: vitals.spo2,
        respiratory_rate: vitals.respiratoryRate,
        gcs: vitals.gcs,
        symptoms: vitals.symptoms ?? null,
        recorded_by: authUser.id,
      })
      .select()
      .single();

    if (error) throw error;

    const triage = calculatePriority({
      systolicBp: vitals.systolicBp,
      spo2: vitals.spo2,
      heartRate: vitals.heartRate,
      gcs: vitals.gcs,
      respiratoryRate: vitals.respiratoryRate,
      temperature: vitals.temperature,
    });

    await supabase
      .from("triage_assessments")
      .insert({
        patient_id: id,

        vital_sign_id: vitalRecord.id,
        priority_level: triage.priority,
        severity_score: triage.score,
        assessment_reason: triage.reason,
      });

    await supabase
      .from("patients")
      .update({
        current_priority: triage.priority,
        updated_at: new Date().toISOString(),
      })
      .eq("id", id);

    return NextResponse.json({
      success: true,
      priority: triage.priority,
      score: triage.score,
      reason: triage.reason,
    });
  } catch (err) {
    const authResponse = authErrorResponse(err);

    if (authResponse) {
      return authResponse;
    }

    console.error(err);

    return NextResponse.json(
      {
        success: false,
        message: "Failed to save vitals",
      },
      { status: 500 }
    );
  }
}
