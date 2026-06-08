import { NextRequest, NextResponse } from "next/server";
import { supabase } from "@/lib/supabase";
import { authenticateRequest, authErrorResponse } from "@/lib/auth";

export async function GET(req: NextRequest) {
  try {
    authenticateRequest(req);

    const { data, error } = await supabase
      .from("patients")
      .select("*")
      .eq("current_priority", "P1")
      .order("created_at", {
        ascending: false,
      });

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

    console.error(error)
    return NextResponse.json(
      { success: false },
      { status: 500 }
    );
  }
}
