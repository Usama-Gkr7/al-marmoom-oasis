// send-push: delivers one notification to the guest's devices through Firebase Cloud Messaging.
// Called by the database (private.dispatch_push) with { "id": <notification id> }, or with
// { "order_id": <uuid> } (private.dispatch_live_order) for the live order tracking card. It needs no
// caller login because it only ever sends what the database already decided to send: it claims an
// unsent, recent push notification once (pushed_at), or an order's new status once
// (claim_live_order_push), so repeated or forged calls send nothing new.
import { createClient } from "npm:@supabase/supabase-js@2.49.4";
import { fail, ok } from "../_shared/http.ts";
import {
  accessToken,
  buildLiveMessage,
  buildMessage,
  coveredByLiveCard,
  isGoneToken,
  type LiveOrder,
  type ServiceAccount,
} from "./fcm.ts";

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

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

/** Sends one prepared FCM message per device; removes devices Firebase says are gone. */
async function deliver(
  account: ServiceAccount,
  bearer: string,
  devices: { id: number; token: string }[],
  build: (token: string) => unknown,
  label: string,
) {
  let sent = 0;
  const gone: number[] = [];
  const failures: string[] = [];
  for (const device of devices) {
    try {
      const res = await fetch(`https://fcm.googleapis.com/v1/projects/${account.project_id}/messages:send`, {
        method: "POST",
        headers: { Authorization: `Bearer ${bearer}`, "Content-Type": "application/json" },
        body: JSON.stringify(build(device.token)),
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
  if (failures.length) console.error(`send-push ${label}:`, failures);
  return { sent, removed: gone.length, failed: failures.length };
}

/** The live order tracking update for one order, to the guest's devices that draw the card. */
async function sendLive(orderId: string, account: ServiceAccount): Promise<Response> {
  const { data: claimed, error } = await db.rpc("claim_live_order_push", { p_order: orderId });
  if (error) {
    console.error("send-push live claim failed:", error.message);
    return fail(500, "SERVER_ERROR", "Could not read the order.");
  }
  if (!claimed) return ok({ sent: 0, skipped: "already sent, not a guest order, too old or alerts off" });
  const live = claimed as LiveOrder & { user_id: string };

  const { data: devices, error: deviceError } = await db.from("push_tokens").select("id, token")
    .eq("user_id", live.user_id).eq("live_updates", true);
  if (deviceError) {
    console.error("send-push live devices failed:", deviceError.message);
    return fail(500, "SERVER_ERROR", "Could not read the devices.");
  }
  if (!devices?.length) return ok({ sent: 0, skipped: "no device draws the live card" });

  let bearer: string;
  try {
    bearer = await accessToken(account);
  } catch (e) {
    console.error("send-push Google token failed:", e);
    return fail(500, "SERVER_ERROR", "Could not reach Firebase.");
  }
  const { user_id: _, ...order } = live;
  return ok(await deliver(account, bearer, devices, (t) => buildLiveMessage(t, order), `live ${live.number}`));
}

Deno.serve(async (req) => {
  if (req.method !== "POST") return fail(405, "METHOD_NOT_ALLOWED", "Use POST.");
  const body = await req.json().catch(() => undefined) as { id?: unknown; order_id?: unknown } | undefined;

  const rawAccount = Deno.env.get("FIREBASE_SERVICE_ACCOUNT");
  if (!rawAccount) return fail(500, "NOT_CONFIGURED", "Push is not set up yet.");
  let account: ServiceAccount;
  try {
    account = JSON.parse(rawAccount) as ServiceAccount;
  } catch {
    return fail(500, "NOT_CONFIGURED", "The Firebase service account is not valid JSON.");
  }

  if (typeof body?.order_id === "string") {
    if (!UUID.test(body.order_id)) return fail(400, "VALIDATION_FAILED", "A valid order id is required.");
    return sendLive(body.order_id, account);
  }
  const id = body?.id;
  if (typeof id !== "number" || !Number.isSafeInteger(id) || id <= 0) {
    return fail(400, "VALIDATION_FAILED", "A notification id is required.");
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

  const { data: allDevices, error: deviceError } = await db.from("push_tokens").select("id, token, live_updates")
    .eq("user_id", note.user_id);
  if (deviceError) {
    console.error("send-push devices failed:", deviceError.message);
    await release(note.id);
    return fail(500, "SERVER_ERROR", "Could not read the devices.");
  }
  // Phones that show the live card already told the guest; they skip the duplicate alert.
  const devices = (allDevices ?? []).filter((d) => !(d.live_updates && coveredByLiveCard(note)));

  const appUrl = Deno.env.get("APP_URL") ?? "https://al-marmoom-oasis.vercel.app";
  let bearer: string;
  try {
    bearer = await accessToken(account);
  } catch (e) {
    console.error("send-push Google token failed:", e);
    await release(note.id);
    return fail(500, "SERVER_ERROR", "Could not reach Firebase.");
  }
  return ok(await deliver(account, bearer, devices, (t) => buildMessage(t, note, appUrl), String(note.id)));
});
