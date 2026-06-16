import { NextRequest } from "next/server";
import { NextResponse } from "next/server";
import jwt from "jsonwebtoken";

export type AuthRole = "DOCTOR" | "NURSE" | "ADMIN" | "RECEPTION";

export type AuthUser = {
  id: string;
  email: string;
  fullName: string;
  role: AuthRole;
};

export type AuthTokenPayload = {
  sub: string;
  email: string;
  fullName: string;
  role: AuthRole;
};

const allowedRoles: AuthRole[] = ["DOCTOR", "NURSE", "ADMIN", "RECEPTION"];

export function normalizeRole(value: unknown): AuthRole | null {
  if (typeof value !== "string") {
    return null;
  }

  const role = value.trim().toUpperCase();

  return allowedRoles.includes(role as AuthRole) ? (role as AuthRole) : null;
}

export function toPublicUser(user: Record<string, unknown>): AuthUser {
  const role = normalizeRole(user.role);

  if (!role) {
    throw new Error("Invalid user role");
  }

  return {
    id: String(user.id),
    email: String(user.email ?? ""),
    fullName: String(user.full_name ?? user.fullName ?? user.email ?? ""),
    role,
  };
}

export function signAuthToken(user: AuthUser) {
  const secret = process.env.JWT_SECRET;

  if (!secret) {
    throw new Error("JWT_SECRET is not configured");
  }

  return jwt.sign(
    {
      email: user.email,
      fullName: user.fullName,
      role: user.role,
    },
    secret,
    {
      subject: user.id,
      expiresIn: "12h",
    }
  );
}

export function getBearerToken(req: NextRequest) {
  const authorization = req.headers.get("authorization");

  if (!authorization?.startsWith("Bearer ")) {
    return null;
  }

  return authorization.slice("Bearer ".length).trim();
}

export function verifyAuthToken(token: string): AuthUser {
  const secret = process.env.JWT_SECRET;

  if (!secret) {
    throw new Error("JWT_SECRET is not configured");
  }

  const decoded = jwt.verify(token, secret) as jwt.JwtPayload;
  const role = normalizeRole(decoded.role);

  if (!decoded.sub || !role) {
    throw new Error("Invalid auth token");
  }

  return {
    id: decoded.sub,
    email: String(decoded.email ?? ""),
    fullName: String(decoded.fullName ?? decoded.email ?? ""),
    role,
  };
}

export function hasAnyRole(user: AuthUser, roles: AuthRole[]) {
  return roles.includes(user.role);
}

export class AuthHttpError extends Error {
  status: number;

  constructor(message: string, status: number) {
    super(message);
    this.status = status;
  }
}

export function authenticateRequest(req: NextRequest) {
  const token = getBearerToken(req);

  if (!token) {
    throw new AuthHttpError("Missing auth token", 401);
  }

  try {
    return verifyAuthToken(token);
  } catch (error) {
    if (isJwtExpiredError(error)) {
      throw new AuthHttpError("Session expired", 401);
    }

    throw new AuthHttpError("Invalid auth token", 401);
  }
}

export function requireAnyRole(
  user: AuthUser,
  roles: AuthRole[],
  message = "You do not have access to this action"
) {
  if (!hasAnyRole(user, roles)) {
    throw new AuthHttpError(message, 403);
  }
}

export function authErrorResponse(error: unknown) {
  if (error instanceof AuthHttpError) {
    return NextResponse.json(
      {
        success: false,
        message: error.message,
      },
      { status: error.status }
    );
  }

  return null;
}

export function isJwtExpiredError(error: unknown) {
  return (
    error instanceof jwt.TokenExpiredError ||
    (typeof error === "object" &&
      error !== null &&
      "name" in error &&
      error.name === "TokenExpiredError")
  );
}
