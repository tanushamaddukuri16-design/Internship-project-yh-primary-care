import { NextRequest, NextResponse } from "next/server";
import {
  authenticateRequest,
  authErrorResponse,
  toPublicUser,
} from "@/lib/auth";
import { supabase } from "@/lib/supabase";

export async function GET(req: NextRequest) {
  try {
    const tokenUser = authenticateRequest(req);

    const { data: user, error } = await supabase
      .from("users")
      .select("*")
      .eq("id", tokenUser.id)
      .single();

    if (error || !user || ("is_active" in user && user.is_active === false)) {
      return NextResponse.json(
        {
          success: false,
          message: "Invalid auth token",
        },
        { status: 401 }
      );
    }

    return NextResponse.json({
      success: true,
      user: toPublicUser(user),
    });
  } catch (error) {
    const authResponse = authErrorResponse(error);

    if (authResponse) {
      return authResponse;
    }

    return NextResponse.json(
      {
        success: false,
        message: "Invalid auth token",
      },
      { status: 401 }
    );
  }
}
