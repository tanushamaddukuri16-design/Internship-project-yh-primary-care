import { supabase } from "./supabase";

export async function generatePatientCode() {
  const { count, error } = await supabase
    .from("patients")
    .select("*", { count: "exact", head: true });

  if (error) {
    throw error;
  }

  const nextNumber = (count ?? 0) + 1;

  return `PAT-${new Date().getFullYear()}-${String(
    nextNumber
  ).padStart(6, "0")}`;
}