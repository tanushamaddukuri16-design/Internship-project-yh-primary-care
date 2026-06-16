import { NextRequest, NextResponse } from "next/server";
import bcrypt from "bcryptjs";
import { supabase } from "@/lib/supabase";
import {
  authenticateRequest,
  authErrorResponse,
  requireAnyRole,
} from "@/lib/auth";
import { updateStaffUserSchema } from "@/validations/admin-users";

export async function PATCH(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  try {
    const authUser = authenticateRequest(req);
    requireAnyRole(authUser, ["ADMIN"], "Only admins can manage users");

    const { id } = await params;
    const body = await req.json();
    const parsed = updateStaffUserSchema.safeParse({
      ...body,
      role: body.role == null ? undefined : String(body.role).toUpperCase(),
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

    const { data: existingUser, error: existingError } = await supabase
      .from("users")
      .select("id,email,full_name,role")
      .eq("id", id)
      .single();

    if (existingError || !existingUser) {
      return NextResponse.json(
        {
          success: false,
          message: "User not found",
        },
        { status: 404 }
      );
    }

    if (!["DOCTOR", "NURSE", "RECEPTION"].includes(existingUser.role)) {
      return NextResponse.json(
        {
          success: false,
          message: "Only staff users can be edited here",
        },
        { status: 400 }
      );
    }

    const updates: Record<string, unknown> = {
      updated_at: new Date().toISOString(),
    };

    const authUpdates: Record<string, unknown> = {};

    if (parsed.data.fullName != null) {
      updates.full_name = parsed.data.fullName;
      authUpdates.user_metadata = {
        full_name: parsed.data.fullName,
        role: parsed.data.role ?? existingUser.role,
      };
    }

    if (parsed.data.email != null) {
      const normalizedEmail = parsed.data.email.trim().toLowerCase();
      updates.email = normalizedEmail;
      authUpdates.email = normalizedEmail;
      authUpdates.email_confirm = true;
    }

    if (parsed.data.role != null) {
      updates.role = parsed.data.role;
      authUpdates.user_metadata = {
        full_name: parsed.data.fullName ?? existingUser.full_name,
        role: parsed.data.role,
      };
    }

    if (parsed.data.isActive != null) {
      updates.is_active = parsed.data.isActive;
    }

    if (parsed.data.password != null) {
      updates.password_hash = await bcrypt.hash(parsed.data.password, 10);
      authUpdates.password = parsed.data.password;
    }

    if (Object.keys(authUpdates).length > 0) {
      const { error: authUpdateError } = await supabase.auth.admin.updateUserById(
        id,
        authUpdates
      );

      if (authUpdateError) {
        throw authUpdateError;
      }
    }

    const { data: user, error } = await supabase
      .from("users")
      .update(updates)
      .eq("id", id)
      .select("id,email,full_name,role,is_active,created_at,updated_at")
      .single();

    if (error) {
      throw error;
    }

    return NextResponse.json({
      success: true,
      user,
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
        message: "Failed to update user",
      },
      { status: 500 }
    );
  }
}

export async function DELETE(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  try {
    const authUser = authenticateRequest(req);
    requireAnyRole(authUser, ["ADMIN"], "Only admins can manage users");

    const { id } = await params;

    if (id === authUser.id) {
      return NextResponse.json(
        {
          success: false,
          message: "You cannot deactivate your own account",
        },
        { status: 400 }
      );
    }

    const { data: user, error } = await supabase
      .from("users")
      .update({
        is_active: false,
        updated_at: new Date().toISOString(),
      })
      .eq("id", id)
      .in("role", ["DOCTOR", "NURSE", "RECEPTION"])
      .select("id,email,full_name,role,is_active,created_at,updated_at")
      .single();

    if (error) {
      throw error;
    }

    return NextResponse.json({
      success: true,
      user,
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
        message: "Failed to deactivate user",
      },
      { status: 500 }
    );
  }
}
