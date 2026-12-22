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
  const link = note.kind === "wallet" ? `${appUrl}/#/home` : `${appUrl}/#/orders`;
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

/** Whether FCM says this device token is gone for good, so it should be removed. */
export function isGoneToken(status: number, body: string): boolean {
  return status === 404 || body.includes("UNREGISTERED") ||
    (status === 400 && body.includes("registration token is not a valid"));
}
