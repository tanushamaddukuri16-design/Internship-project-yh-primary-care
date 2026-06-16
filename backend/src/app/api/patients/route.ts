import { NextRequest, NextResponse } from "next/server";
import { createPatientSchema } from "@/validations/patient";
import { generatePatientCode } from "@/lib/patient-code";
import { generateQRCode } from "@/lib/qr";
import { supabase } from "@/lib/supabase";
import {
  authenticateRequest,
  authErrorResponse,
  requireAnyRole,
} from "@/lib/auth";

export async function POST(req: NextRequest) {
  try {
    const authUser = authenticateRequest(req);
    requireAnyRole(
      authUser,
      ["RECEPTION", "ADMIN"],
      "Only receptionists can register patients"
    );

    const body = await req.json();

    const parsed = createPatientSchema.safeParse(body);

    if (!parsed.success) {
      return NextResponse.json(
        {
          success: false,
          errors: parsed.error.flatten(),
        },
        { status: 400 }
      );
    }

    const patientCode = await generatePatientCode();

    const qrCode = await generateQRCode(patientCode);

    const { data, error } = await supabase
      .from("patients")
      .insert({
        patient_code: patientCode,
        first_name: parsed.data.firstName,
        last_name: parsed.data.lastName ?? null,
        age: parsed.data.age,
        gender: parsed.data.gender,
        phone: parsed.data.phone ?? null,
        qr_code: qrCode,
        current_priority: "P4",
        status: "WAITING",
        created_by: authUser.id,
      })
      .select()
      .single();

    if (error) {
      throw error;
    }

    return NextResponse.json({
      success: true,
      patient: data,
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
        message: "Failed to create patient",
      },
      { status: 500 }
    );
  }
}

export async function GET(req: NextRequest) {
  try {
    authenticateRequest(req);

    const searchParams = req.nextUrl.searchParams;

    const page = Number(searchParams.get("page") || "1");
    const limit = Number(searchParams.get("limit") || "20");

    const from = (page - 1) * limit;
    const to = from + limit - 1;

    const { data, count, error } = await supabase
      .from("patients")
      .select("*", { count: "exact" })
      .order("created_at", { ascending: false })
      .range(from, to);

    if (error) throw error;

    return NextResponse.json({
      success: true,

      pagination: {
        page,
        limit,
        total: count ?? 0,
        totalPages: Math.ceil((count ?? 0) / limit),
      },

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
        message: "Failed to fetch patients",
      },
      { status: 500 }
    );
  }
}
