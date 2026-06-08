import { NextRequest, NextResponse } from "next/server";
import { supabase } from "@/lib/supabase";
import { authenticateRequest, authErrorResponse } from "@/lib/auth";

const allowedStatuses = [
  "WAITING",
  "IN_TREATMENT",
  "OBSERVATION",
  "ADMITTED",
  "DISCHARGED",
];

export async function GET(req: NextRequest) {
  try {
    authenticateRequest(req);

    const search =
      req.nextUrl.searchParams.get("search")?.trim();

    if (!search) {
      return NextResponse.json({
        success: true,
        patients: [],
      });
    }

    const normalizedStatus = search.toUpperCase().replace(/[\s-]+/g, "_");
    const filters = [
      `patient_code.ilike.%${search}%`,
      `first_name.ilike.%${search}%`,
      `last_name.ilike.%${search}%`,
      `phone.ilike.%${search}%`,
    ];

    if (allowedStatuses.includes(normalizedStatus)) {
      filters.push(`status.eq.${normalizedStatus}`);
    }

    const { data, error } = await supabase
      .from("patients")
      .select("*")
      .or(filters.join(","))
      .order("created_at", { ascending: false })
      .limit(20);

    if (error) throw error;

    return NextResponse.json({
      success: true,
      patients: data,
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
        message: "Failed to search patients",
      },
      { status: 500 }
    );
  }
}
