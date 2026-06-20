import { NextRequest, NextResponse } from "next/server";
import bcrypt from "bcryptjs";
import { supabase } from "@/lib/supabase";
import {
  authenticateRequest,
  authErrorResponse,
  requireAnyRole,
} from "@/lib/auth";
import { createStaffUserSchema } from "@/validations/admin-users";

export async function GET(req: NextRequest) {
  try {
    const authUser = authenticateRequest(req);
    requireAnyRole(authUser, ["ADMIN"], "Only admins can manage users");

    const { data, error } = await supabase
      .from("users")
      .select("id,email,full_name,role,is_active,created_at,updated_at")
      .in("role", ["DOCTOR", "NURSE", "RECEPTION"])
      .order("role", { ascending: true })
      .order("full_name", { ascending: true });

    if (error) {
      throw error;
    }

    return NextResponse.json({
      success: true,
      users: data ?? [],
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
        message: "Failed to load users",
      },
      { status: 500 }
    );
  }
}

export async function POST(req: NextRequest) {
  let createdAuthUserId: string | null = null;

  try {
    const authUser = authenticateRequest(req);
    requireAnyRole(authUser, ["ADMIN"], "Only admins can manage users");

    const body = await req.json();
    const parsed = createStaffUserSchema.safeParse({
      ...body,
      role: String(body.role ?? "").toUpperCase(),
    });

    if (!parsed.success) {
      return NextResponse.json(
        {
          success: false,
          errors: parsed.error.flatten(),
        },
        { status: 400 }
      );
    }

    const { fullName, email, password, role } = parsed.data;
    const normalizedEmail = email.trim().toLowerCase();
    const passwordHash = await bcrypt.hash(password, 10);

    const { data: authData, error: authError } =
      await supabase.auth.admin.createUser({
        email: normalizedEmail,
        password,
        email_confirm: true,
        user_metadata: {
          full_name: fullName,
          role,
        },
      });

    if (authError || !authData.user) {
      throw authError ?? new Error("Failed to create auth user");
    }

    createdAuthUserId = authData.user.id;

    const now = new Date().toISOString();

    const { data: user, error } = await supabase
      .from("users")
      .upsert(
        {
          id: authData.user.id,
          email: normalizedEmail,
          password_hash: passwordHash,
          full_name: fullName,
          role,
          is_active: true,
          updated_at: now,
        },
        { onConflict: "id" }
      )
      .select("id,email,full_name,role,is_active,created_at,updated_at")
      .single();

    if (error) {
      throw error;
    }

    return NextResponse.json(
      {
        success: true,
        user,
      },
      { status: 201 }
    );
  } catch (error) {
    if (createdAuthUserId) {
      await supabase.auth.admin.deleteUser(createdAuthUserId);
    }

    const authResponse = authErrorResponse(error);

    if (authResponse) {
      return authResponse;
    }

    console.error(error);

    return NextResponse.json(
      {
        success: false,
        message: "Failed to create user",
      },
      { status: 500 }
    );
  }
}
