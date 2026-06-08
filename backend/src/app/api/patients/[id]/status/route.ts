import { NextRequest, NextResponse } from "next/server";
import { supabase } from "@/lib/supabase";
import {
  authenticateRequest,
  authErrorResponse,
  requireAnyRole,
} from "@/lib/auth";

export async function PATCH(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  try {
    const authUser = authenticateRequest(req);
    requireAnyRole(
      authUser,
      ["DOCTOR", "ADMIN"],
      "Only doctors can update patient status"
    );

    const { id } = await params;

    const body = await req.json();
    const nextStatus = String(body.status ?? "").trim().toUpperCase();

    const allowedStatuses = [
      "WAITING",
      "IN_TREATMENT",
      "OBSERVATION",
      "ADMITTED",
      "DISCHARGED",
    ];

    if (!allowedStatuses.includes(nextStatus)) {
      return NextResponse.json(
        { success: false, message: "Invalid status" },
        { status: 400 }
      );
    }

    const { data, error } = await supabase
      .from("patients")
      .update({
        status: nextStatus,
        updated_at: new Date().toISOString(),
      })
      .eq("id", id)
      .select()
      .single();

    if (error) throw error;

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
    return NextResponse.json({ success: false }, { status: 500 });
  }
}
