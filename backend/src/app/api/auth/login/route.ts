import { NextRequest, NextResponse } from "next/server";
import bcrypt from "bcryptjs";
import { z } from "zod";
import { supabase } from "@/lib/supabase";
import { normalizeRole, signAuthToken, toPublicUser } from "@/lib/auth";

const loginSchema = z.object({
  email: z.string().email(),
  password: z.string().min(1),
  role: z.string().optional(),
});

export async function POST(req: NextRequest) {
  try {
    const body = await req.json();
    const parsed = loginSchema.safeParse(body);

    if (!parsed.success) {
      return NextResponse.json(
        {
          success: false,
          errors: parsed.error.flatten(),
        },
        { status: 400 }
      );
    }

    const { email, password } = parsed.data;
    const requestedRole = normalizeRole(parsed.data.role);

    if (parsed.data.role && !requestedRole) {
      return NextResponse.json(
        {
          success: false,
          message: "Invalid role",
        },
        { status: 400 }
      );
    }

    const { data: user, error } = await supabase
      .from("users")
      .select("*")
      .ilike("email", email.trim())
      .single();

    if (error || !user) {
      return NextResponse.json(
        {
          success: false,
          message: "Invalid email or password",
        },
        { status: 401 }
      );
    }

    if ("is_active" in user && user.is_active === false) {
      return NextResponse.json(
        {
          success: false,
          message: "User account is inactive",
        },
        { status: 403 }
      );
    }

    const passwordHash = String(user.password_hash ?? "");
    const passwordMatches =
      passwordHash.length > 0 && (await bcrypt.compare(password, passwordHash));

    if (!passwordMatches) {
      return NextResponse.json(
        {
          success: false,
          message: "Invalid email or password",
        },
        { status: 401 }
      );
    }

    const publicUser = toPublicUser(user);

    if (requestedRole && publicUser.role !== requestedRole) {
      return NextResponse.json(
        {
          success: false,
          message: "This user is not assigned to the selected role",
        },
        { status: 403 }
      );
    }

    const token = signAuthToken(publicUser);

    return NextResponse.json({
      success: true,
      token,
      tokenType: "Bearer",
      expiresIn: "12h",
      user: publicUser,
    });
  } catch (error) {
    console.error(error);

    return NextResponse.json(
      {
        success: false,
        message: "Failed to sign in",
      },
      { status: 500 }
    );
  }
}
