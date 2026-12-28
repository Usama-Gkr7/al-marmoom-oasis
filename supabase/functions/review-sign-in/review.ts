// Pure checks for the store-review sign-in, kept apart from the server so they can be tested.

/** Wrong codes allowed in the lock window before the review account locks. */
export const MAX_FAILURES = 5;

/** How long the lock lasts, in minutes. */
export const LOCK_MINUTES = 15;

/** Lower-case, trimmed email; empty when it is not a plausible address. */
export function cleanEmail(raw: unknown): string {
  if (typeof raw !== "string") return "";
  const e = raw.trim().toLowerCase();
  return e.length <= 254 && /^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(e) ? e : "";
}

/** A six-digit code, or empty. */
export function cleanCode(raw: unknown): string {
  return typeof raw === "string" && /^\d{6}$/.test(raw.trim()) ? raw.trim() : "";
}

/** Compares two codes in the same time whatever they hold, so timing reveals nothing. */
export function sameCode(a: string, b: string): boolean {
  const x = new TextEncoder().encode(a);
  const y = new TextEncoder().encode(b);
  let diff = x.length ^ y.length;
  for (let i = 0; i < Math.max(x.length, y.length); i++) diff |= (x[i] ?? 0) ^ (y[i] ?? 0);
  return diff === 0;
}

/** Whether a sign-in may be tried: off unless both secrets are set, and not while locked. */
export function decide(
  input: { email: string; code: string },
  config: { email: string; code: string },
  recentFailures: number,
): "off" | "not_review" | "locked" | "check" {
  if (!cleanEmail(config.email) || !cleanCode(config.code)) return "off";
  if (!input.email || input.email !== cleanEmail(config.email)) return "not_review";
  if (recentFailures >= MAX_FAILURES) return "locked";
  return "check";
}
