// review-sign-in: lets the one App Store / Play Store review account sign in with a fixed code,
// because reviewers cannot receive our email codes. The app calls it instead of the email code
// for that one address (REVIEW_EMAIL in its build config) and sends that address no email. The
// server checks against its own secrets (REVIEW_EMAIL, REVIEW_CODE); with either unset it refuses
// everything. Five wrong codes lock it for 15 minutes. It only ever signs in a guest account.
import { createClient } from "npm:@supabase/supabase-js@2.49.4";
import { fail, ok } from "../_shared/http.ts";
import { cleanCode, cleanEmail, decide, LOCK_MINUTES, sameCode } from "./review.ts";

/** The project's secret key: the new SUPABASE_SECRET_KEYS, or the legacy service role key until it retires. */
function secretKey(): string {
  try {
    const keys = JSON.parse(Deno.env.get("SUPABASE_SECRET_KEYS") ?? "{}") as Record<string, string>;
    const key = keys.default ?? Object.values(keys)[0];
    if (key) return key;
  } catch {
    // fall through to the legacy key
  }
  return Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
}

const url = Deno.env.get("SUPABASE_URL")!;
const db = createClient(url, secretKey(), { auth: { persistSession: false, autoRefreshToken: false } });

// The web app calls this from the browser, so it answers CORS. No cookies are used.
const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};
const withCors = (r: Response) => {
  for (const [k, v] of Object.entries(cors)) r.headers.set(k, v);
  return r;
};
// One answer for every refusal before the code is checked, so the function reveals nothing.
const wrongCode = () => fail(401, "INVALID_CODE", "That code is not right.");

async function handle(req: Request): Promise<Response> {
  if (req.method !== "POST") return fail(405, "METHOD_NOT_ALLOWED", "Use POST.");
  const body = await req.json().catch(() => ({})) as { email?: unknown; code?: unknown };
  const email = cleanEmail(body.email);
  const code = cleanCode(body.code);
  if (!email || !code) return wrongCode();

  const config = { email: Deno.env.get("REVIEW_EMAIL") ?? "", code: Deno.env.get("REVIEW_CODE") ?? "" };
  const step = decide({ email, code }, config);
  if (step === "off" || step === "not_review") return wrongCode();

  // Reserve the attempt (counted as wrong until the code matches) in one locked step, so parallel
  // requests cannot all slip under the limit; null means five wrong codes in the window.
  const attempt = await db.rpc("review_sign_in_begin", { p_minutes: LOCK_MINUTES });
  if (attempt.error) {
    console.error("review-sign-in: attempt log unreadable:", attempt.error.message);
    return fail(500, "SERVER_ERROR", "Please try again.");
  }
  if (attempt.data === null) return fail(429, "RATE_LIMITED", "Too many wrong codes. Wait 15 minutes and try again.");
  if (!sameCode(code, cleanCode(config.code))) return wrongCode();

  // The review account is created on first use, already confirmed.
  const created = await db.auth.admin.createUser({ email, email_confirm: true });
  if (created.error && !/already|registered|exists/i.test(created.error.message)) {
    console.error("review-sign-in: could not create the review account:", created.error.message);
    return fail(500, "SERVER_ERROR", "Please try again.");
  }

  // A link made here is not emailed; its token is exchanged for a session straight away.
  const link = await db.auth.admin.generateLink({ type: "magiclink", email });
  const userId = link.data?.user?.id;
  const tokenHash = link.data?.properties?.hashed_token;
  if (link.error || !userId || !tokenHash) {
    console.error("review-sign-in: could not make a sign-in link:", link.error?.message);
    return fail(500, "SERVER_ERROR", "Please try again.");
  }

  // Never a staff or admin account, even if REVIEW_EMAIL is set to one by mistake.
  const profile = await db.from("profiles").select("user_type, full_name").eq("id", userId).maybeSingle();
  if (profile.error || profile.data?.user_type !== "guest") {
    console.error("review-sign-in: refused, the review email is not a guest account");
    return wrongCode();
  }
  if (!(profile.data.full_name ?? "").trim()) {
    const named = await db.from("profiles").update({ full_name: "App Review" }).eq("id", userId);
    if (named.error) console.error("review-sign-in: could not name the review account:", named.error.message);
  }

  const auth = createClient(url, secretKey(), { auth: { persistSession: false, autoRefreshToken: false } });
  const signed = await auth.auth.verifyOtp({ token_hash: tokenHash, type: "magiclink" });
  const session = signed.data?.session;
  if (signed.error || !session) {
    console.error("review-sign-in: could not open a session:", signed.error?.message);
    return fail(500, "SERVER_ERROR", "Please try again.");
  }
  const marked = await db.rpc("review_sign_in_succeeded", { p_id: attempt.data });
  if (marked.error) console.error("review-sign-in: could not mark the attempt:", marked.error.message);
  return ok({ access_token: session.access_token, refresh_token: session.refresh_token, expires_in: session.expires_in });
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response(null, { status: 204, headers: cors });
  try {
    return withCors(await handle(req));
  } catch (e) {
    console.error("review-sign-in failed:", e instanceof Error ? e.message : e);
    return withCors(fail(500, "SERVER_ERROR", "Please try again."));
  }
});
