import { NextRequest, NextResponse } from "next/server";
import { supabase } from "@/lib/supabase";
import { authenticateRequest, authErrorResponse } from "@/lib/auth";

export async function GET(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  try {
    authenticateRequest(req);

    const { id } = await params;

    const { data: patient, error: patientError } =
      await supabase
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

    const { data: vitalsHistory } =
      await supabase
        .from("vital_signs")
        .select("*")
        .eq("patient_id", id)
        .order("recorded_at", {
          ascending: false,
        });

    const { data: triageHistory } =
      await supabase
        .from("triage_assessments")
        .select("*")
        .eq("patient_id", id)
        .order("calculated_at", {
          ascending: false,
        });

    return NextResponse.json({
      success: true,

      patient,

      latestVitals:
        vitalsHistory?.[0] ?? null,

      latestTriage:
        triageHistory?.[0] ?? null,

      vitalsHistory:
        vitalsHistory ?? [],

      triageHistory:
        triageHistory ?? [],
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
        message:
          "Failed to fetch patient details",
      },
      {
        status: 500,
      }
    );
  }
}
