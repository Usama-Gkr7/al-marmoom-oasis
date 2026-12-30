// Firebase Cloud Messaging (HTTP v1): a Google access token from the service account, and messages.

export type ServiceAccount = { client_email: string; private_key: string; project_id: string };

export type PushNote = {
  title: string;
  body: string;
  kind: string;
  data: Record<string, unknown>;
};

const SCOPE = "https://www.googleapis.com/auth/firebase.messaging";
const TOKEN_URL = "https://oauth2.googleapis.com/token";

let cached: { token: string; expiresAt: number } | undefined;

function base64url(bytes: Uint8Array | string): string {
  const raw = typeof bytes === "string" ? new TextEncoder().encode(bytes) : bytes;
  return btoa(String.fromCharCode(...raw)).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}

async function signingKey(pem: string): Promise<CryptoKey> {
  const der = Uint8Array.from(
    atob(pem.replace(/-----[^-]+-----/g, "").replace(/\s+/g, "")),
    (c) => c.charCodeAt(0),
  );
  return crypto.subtle.importKey("pkcs8", der, { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" }, false, ["sign"]);
}

/** A short-lived Google access token for FCM, reused until a minute before it expires. */
export async function accessToken(sa: ServiceAccount, now = Date.now()): Promise<string> {
  if (cached && cached.expiresAt - 60_000 > now) return cached.token;
  const iat = Math.floor(now / 1000);
  const unsigned = `${base64url(JSON.stringify({ alg: "RS256", typ: "JWT" }))}.${
    base64url(JSON.stringify({ iss: sa.client_email, scope: SCOPE, aud: TOKEN_URL, iat, exp: iat + 3600 }))
  }`;
  const signature = new Uint8Array(
    await crypto.subtle.sign("RSASSA-PKCS1-v1_5", await signingKey(sa.private_key), new TextEncoder().encode(unsigned)),
  );
  const res = await fetch(TOKEN_URL, {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({
      grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
      assertion: `${unsigned}.${base64url(signature)}`,
    }),
  });
  if (!res.ok) throw new Error(`Google token request failed: ${res.status} ${await res.text()}`);
  const json = await res.json() as { access_token: string; expires_in: number };
  cached = { token: json.access_token, expiresAt: now + json.expires_in * 1000 };
  return json.access_token;
}

/** The FCM message for one device. Data values must be strings. */
export function buildMessage(token: string, note: PushNote, appUrl: string) {
  const data: Record<string, string> = { kind: note.kind };
  for (const [k, v] of Object.entries(note.data)) if (v != null) data[k] = String(v);
  // A tap opens that order's details when the note names one (an id we made, so a UUID), else the list.
  const orderId = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(data.order_id ?? "")
    ? data.order_id
    : null;
  const link = note.kind === "wallet"
    ? `${appUrl}/#/home`
    : orderId
    ? `${appUrl}/#/order/${orderId}`
    : `${appUrl}/#/orders`;
  return {
    message: {
      token,
      notification: { title: note.title, body: note.body },
      data,
      android: { priority: "HIGH", notification: { channel_id: "orders", tag: data.order_id ?? data.entry_id } },
      webpush: { fcm_options: { link }, notification: { icon: `${appUrl}/icons/Icon-192.png` } },
      apns: { payload: { aps: { sound: "default" } } },
    },
  };
}

/** One order's live tracking state, from claim_live_order_push. */
export type LiveOrder = {
  order_id: string;
  number: string;
  type: string;
  status: string;
  station: string | null;
  ahead: number;
  placed_at_ms: number;
  prep_minutes: number;
  activity: string | null;
  items: string;
  /** A photo built into the app (its name) or an admin upload (https URL); art is the fallback. */
  photo?: string | null;
  art?: string | null;
};

/** A silent data message the Android app turns into its pinned live tracking notification. It
 * replaces any older update for the same order still waiting (collapse key) and expires after 15
 * minutes, so a phone that was off never shows a stale step. */
export function buildLiveMessage(token: string, o: LiveOrder) {
  const data: Record<string, string> = { kind: "live_order" };
  for (const [k, v] of Object.entries(o)) if (v != null) data[k] = String(v);
  return {
    message: {
      token,
      data,
      android: { priority: "HIGH", ttl: "900s", collapse_key: `live-${o.order_id}` },
    },
  };
}

/** Whether a device that shows the live card should skip this ordinary notification, because the
 * card already tells the guest (food ready, ticket called). */
export function coveredByLiveCard(note: PushNote): boolean {
  return (note.kind === "order" || note.kind === "ticket") && note.data.status === "ready";
}

/** Whether FCM says this device token is gone for good, so it should be removed. */
export function isGoneToken(status: number, body: string): boolean {
  return status === 404 || body.includes("UNREGISTERED") ||
    (status === 400 && body.includes("registration token is not a valid"));
}
