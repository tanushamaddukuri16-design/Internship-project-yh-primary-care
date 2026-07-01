import { NextRequest, NextResponse } from "next/server";
import { supabase } from "@/lib/supabase";
import { authenticateRequest, authErrorResponse, requireAnyRole } from "@/lib/auth";
import { overrideTriageSchema } from "@/validations/vitals";

export async function GET(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  try {
    authenticateRequest(req);
    const { id } = await params;

    const { data: patient, error: patientError } = await supabase
      .from("patients")
      .select("*")
      .eq("id", id)
      .single();

    if (patientError || !patient) {
      return NextResponse.json(
        {
          success: false,
          message: "Patient not found",
        },
        { status: 404 }
      );
    }

    const { data: vitalsHistory } = await supabase
      .from("vital_signs")
      .select("*")
      .eq("patient_id", id)
      .order("recorded_at", {
        ascending: false,
      });

    const { data: triageHistory } = await supabase
      .from("triage_assessments")
      .select("*")
      .eq("patient_id", id)
      .order("calculated_at", {
        ascending: false,
      });

    return NextResponse.json({
      success: true,
      patient,
      latestVitals: vitalsHistory?.[0] ?? null,
      latestTriage: triageHistory?.[0] ?? null,
      vitalsHistory: vitalsHistory ?? [],
      triageHistory: triageHistory ?? [],
    });
  } catch (error) {
    const authResponse = authErrorResponse(error);
    if (authResponse) {
      return authResponse;
    }
    console.error(error);
    return NextResponse.json(
      {
        success: false,
        message: "Failed to fetch patient details",
      },
      {
        status: 500,
      }
    );
  }
}

export async function PATCH(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  try {
    const user = authenticateRequest(req);
    requireAnyRole(user, ["DOCTOR"], "Only doctors can override triage priority");

    const { id } = await params;
    const json = await req.json();
    const parsed = overrideTriageSchema.safeParse(json);

    if (!parsed.success) {
      return NextResponse.json(
        {
          success: false,
          message: "Invalid override payload",
          errors: parsed.error.flatten(),
        },
        { status: 400 }
      );
    }

    const { priorityLevel, overrideReason } = parsed.data;

    // Get patient's latest vitals, since vital_sign_id is required
    const { data: latestVitals } = await supabase
      .from("vital_signs")
      .select("*")
      .eq("patient_id", id)
      .order("recorded_at", { ascending: false })
      .limit(1)
      .single();

    if (!latestVitals) {
      return NextResponse.json(
        {
          success: false,
          message: "Cannot override triage before vitals are recorded",
        },
        { status: 400 }
      );
    }

    // Get patient's latest triage row, to carry forward case_type/avpu/severity
    const { data: latestTriage } = await supabase
      .from("triage_assessments")
      .select("*")
      .eq("patient_id", id)
      .order("calculated_at", { ascending: false })
      .limit(1)
      .single();

    const { data: newTriage, error: insertError } = await supabase
      .from("triage_assessments")
      .insert({
        patient_id: id,
        vital_sign_id: latestVitals.id,
        priority_level: priorityLevel,
        severity_score: latestTriage?.severity_score ?? 0,
        assessment_reason: overrideReason
          ? `Manually overridden by doctor: ${overrideReason}`
          : "Manually overridden by doctor",
        case_type: latestTriage?.case_type ?? null,
        avpu: latestTriage?.avpu ?? null,
        priority_source: "manual_override",
        overridden_by: user.id,
        override_reason: overrideReason ?? null,
        calculated_at: new Date().toISOString(),
      })
      .select()
      .single();

    if (insertError || !newTriage) {
      console.error(insertError);
      return NextResponse.json(
        {
          success: false,
          message: "Failed to save triage override",
        },
        { status: 500 }
      );
    }

    return NextResponse.json({ success: true, triage: newTriage });
  } catch (error) {
    const authResponse = authErrorResponse(error);
    if (authResponse) {
      return authResponse;
    }
    console.error(error);
    return NextResponse.json(
      {
        success: false,
        message: "Failed to override triage priority",
      },
      { status: 500 }
    );
  }
}