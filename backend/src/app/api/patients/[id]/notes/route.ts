import { NextRequest, NextResponse } from "next/server";
import { supabase } from "@/lib/supabase";
import { createNoteSchema } from "@/validations/notes";
import {
  authenticateRequest,
  authErrorResponse,
  requireAnyRole,
} from "@/lib/auth";

export async function POST(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  try {
    const { id } = await params;
    const authUser = authenticateRequest(req);
    requireAnyRole(authUser, ["DOCTOR", "ADMIN"], "Only doctors can add clinical notes");

    const body = await req.json();

    const parsed = createNoteSchema.safeParse(body);

    if (!parsed.success) {
      return NextResponse.json(
        { success: false, errors: parsed.error.flatten() },
        { status: 400 }
      );
    }

    const { data, error } = await supabase
      .from("patient_notes")
      .insert({
        patient_id: id,
        doctor_id: authUser.id,
        note: parsed.data.note,
      })
      .select()
      .single();

    if (error) throw error;

    return NextResponse.json({
      success: true,
      note: data,
    });
  } catch (error) {
    const authResponse = authErrorResponse(error);

    if (authResponse) {
      return authResponse;
    }

    console.error(error);

    return NextResponse.json(
      { success: false, message: "Failed to add note" },
      { status: 500 }
    );
  }
}

export async function GET(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  try {
    authenticateRequest(req);

    const { id } = await params;

    const { data, error } = await supabase
      .from("patient_notes")
      .select("*")
      .eq("patient_id", id)
      .order("created_at", {
        ascending: false,
      });

    if (error) throw error;

    return NextResponse.json({
      success: true,
      notes: data,
    });
  } catch (error) {
    const authResponse = authErrorResponse(error);

    if (authResponse) {
      return authResponse;
    }

    console.error(error)
    return NextResponse.json(
      { success: false },
      { status: 500 }
    );
  }
}
