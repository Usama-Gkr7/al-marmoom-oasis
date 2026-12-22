// send-push: delivers one notification to the guest's devices through Firebase Cloud Messaging.
// Called by the database (private.dispatch_push) with { "id": <notification id> }. It needs no caller
// login because it only ever sends what the database already decided to send: it claims an unsent,
// recent push notification once (pushed_at), so repeated or forged calls send nothing new.
import { createClient } from "npm:@supabase/supabase-js@2.49.4";
import { fail, ok } from "../_shared/http.ts";
import { accessToken, buildMessage, isGoneToken, type ServiceAccount } from "./fcm.ts";

const FRESH_MINUTES = 15;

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

const db = createClient(Deno.env.get("SUPABASE_URL")!, secretKey(), { auth: { persistSession: false } });

/** Gives a claimed notification back, so a later call can send it after a failure before sending. */
async function release(id: number) {
  const { error } = await db.from("notifications").update({ pushed_at: null }).eq("id", id);
  if (error) console.error("send-push release failed:", error.message);
}

Deno.serve(async (req) => {
  if (req.method !== "POST") return fail(405, "METHOD_NOT_ALLOWED", "Use POST.");
  const id = await req.json().then((b) => (b as { id?: unknown }).id).catch(() => undefined);
  if (typeof id !== "number" || !Number.isSafeInteger(id) || id <= 0) {
    return fail(400, "VALIDATION_FAILED", "A notification id is required.");
  }

  const rawAccount = Deno.env.get("FIREBASE_SERVICE_ACCOUNT");
  if (!rawAccount) return fail(500, "NOT_CONFIGURED", "Push is not set up yet.");
  let account: ServiceAccount;
  try {
    account = JSON.parse(rawAccount) as ServiceAccount;
  } catch {
    return fail(500, "NOT_CONFIGURED", "The Firebase service account is not valid JSON.");
  }

  // Claim the notification so it is sent at most once.
  const since = new Date(Date.now() - FRESH_MINUTES * 60_000).toISOString();
  const { data: note, error: claimError } = await db.from("notifications")
    .update({ pushed_at: new Date().toISOString() })
    .eq("id", id).eq("push", true).is("pushed_at", null).gte("created_at", since)
    .select("id, user_id, kind, title, body, data").maybeSingle();
  if (claimError) {
    console.error("send-push claim failed:", claimError.message);
    return fail(500, "SERVER_ERROR", "Could not read the notification.");
  }
  if (!note) return ok({ sent: 0, removed: 0, skipped: "already sent, not a push, too old or not found" });

  const { data: devices, error: deviceError } = await db.from("push_tokens").select("id, token").eq("user_id", note.user_id);
  if (deviceError) {
    console.error("send-push devices failed:", deviceError.message);
    await release(note.id);
    return fail(500, "SERVER_ERROR", "Could not read the devices.");
  }

  const appUrl = Deno.env.get("APP_URL") ?? "https://al-marmoom-oasis.vercel.app";
  let bearer: string;
  try {
    bearer = await accessToken(account);
  } catch (e) {
    console.error("send-push Google token failed:", e);
    await release(note.id);
    return fail(500, "SERVER_ERROR", "Could not reach Firebase.");
  }
  let sent = 0;
  const gone: number[] = [];
  const failures: string[] = [];
  for (const device of devices ?? []) {
    try {
      const res = await fetch(`https://fcm.googleapis.com/v1/projects/${account.project_id}/messages:send`, {
        method: "POST",
        headers: { Authorization: `Bearer ${bearer}`, "Content-Type": "application/json" },
        body: JSON.stringify(buildMessage(device.token, note, appUrl)),
      });
      if (res.ok) {
        sent++;
        continue;
      }
      const body = await res.text();
      if (isGoneToken(res.status, body)) gone.push(device.id);
      else failures.push(`${res.status}: ${body.slice(0, 200)}`);
    } catch (e) {
      failures.push(String(e));
    }
  }
  if (gone.length) await db.from("push_tokens").delete().in("id", gone);
  if (failures.length) console.error(`send-push ${note.id}:`, failures);
  return ok({ sent, removed: gone.length, failed: failures.length });
});
