import { NextRequest, NextResponse } from "next/server";
import { supabase } from "@/lib/supabase";
import { authenticateRequest, authErrorResponse } from "@/lib/auth";

const priorityRank: Record<string, number> = {
  P1: 1,
  P2: 2,
  P3: 3,
  P4: 4,
  P5: 5,
};

export async function GET(req: NextRequest) {
  try {
    authenticateRequest(req);

    const { data: patients, error } = await supabase
      .from("patients")
      .select(`
        id,
        patient_code,
        first_name,
        last_name,
        age,
        gender,
        current_priority,
        status,
        created_at
      `);

    if (error) {
      throw error;
    }

    const sortedPatients = [...(patients || [])].sort((a, b) => {
      const priorityComparison =
        (priorityRank[a.current_priority ?? ""] ?? 999) -
        (priorityRank[b.current_priority ?? ""] ?? 999);

      if (priorityComparison !== 0) {
        return priorityComparison;
      }

      return (
        new Date(b.created_at).getTime() -
        new Date(a.created_at).getTime()
      );
    });

    const formattedPatients = sortedPatients.map((patient) => ({
      id: patient.id,
      patientCode: patient.patient_code,
      name: `${patient.first_name ?? ""} ${patient.last_name ?? ""}`.trim(),
      age: patient.age,
      gender: patient.gender,
      priority: patient.current_priority ?? "P4",
      status: patient.status ?? "WAITING",
      createdAt: patient.created_at,
    }));

    const summary = {
      totalPatients: patients?.length ?? 0,

      p1:
        patients?.filter(
          (patient) => patient.current_priority === "P1"
        ).length ?? 0,

      p2:
        patients?.filter(
          (patient) => patient.current_priority === "P2"
        ).length ?? 0,

      p3:
        patients?.filter(
          (patient) => patient.current_priority === "P3"
        ).length ?? 0,
    
      p4:
      patients?.filter(
        (patient) => patient.current_priority === "P4"
      ).length ?? 0,

      p5:
      patients?.filter(
        (patient) => !patient.current_priority || patient.current_priority === "P5"
      ).length ?? 0,
    };

    return NextResponse.json({
      success: true,
      timestamp: new Date().toISOString(),
      summary,
      patients: formattedPatients,
    });
  } catch (error) {
    const authResponse = authErrorResponse(error);

    if (authResponse) {
      return authResponse;
    }

    console.error("Dashboard Error:", error);

    return NextResponse.json(
      {
        success: false,
        message: "Failed to load dashboard",
      },
      {
        status: 500,
      }
    );
  }
}
