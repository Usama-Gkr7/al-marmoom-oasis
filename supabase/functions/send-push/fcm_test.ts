import { deepStrictEqual as assertEquals } from "node:assert";
import { buildMessage, isGoneToken } from "./fcm.ts";

Deno.test("a ready order links to the orders screen and sends string data only", () => {
  const m = buildMessage("tok", {
    kind: "order",
    title: "Your order A105 is ready",
    body: "Collect it at the counter.",
    data: { order_id: "u1", number: "A105", status: "ready", missing: null },
  }, "https://app.example");
  assertEquals(m.message.webpush.fcm_options.link, "https://app.example/#/orders");
  assertEquals(m.message.data, { kind: "order", order_id: "u1", number: "A105", status: "ready" });
  assertEquals(m.message.android.notification.tag, "u1");
});

Deno.test("money notifications open the home screen", () => {
  const m = buildMessage("tok", { kind: "wallet", title: "AED 200 added", body: "", data: { entry_id: 7 } }, "https://a");
  assertEquals(m.message.webpush.fcm_options.link, "https://a/#/home");
  assertEquals(m.message.data.entry_id, "7");
});

Deno.test("only tokens Firebase reports as gone are removed", () => {
  assertEquals(isGoneToken(404, ""), true);
  assertEquals(isGoneToken(400, '{"error":{"details":[{"errorCode":"UNREGISTERED"}]}}'), true);
  assertEquals(isGoneToken(500, "internal"), false);
  assertEquals(isGoneToken(429, "QUOTA_EXCEEDED"), false);
});

Deno.test("signs a Google token request with the service account key, and reuses the token", async () => {
  const pair = await crypto.subtle.generateKey(
    { name: "RSASSA-PKCS1-v1_5", modulusLength: 2048, publicExponent: new Uint8Array([1, 0, 1]), hash: "SHA-256" },
    true,
    ["sign", "verify"],
  );
  const der = new Uint8Array(await crypto.subtle.exportKey("pkcs8", pair.privateKey));
  const pem = `-----BEGIN PRIVATE KEY-----\n${btoa(String.fromCharCode(...der))}\n-----END PRIVATE KEY-----\n`;
  const calls: string[] = [];
  const realFetch = globalThis.fetch;
  globalThis.fetch = (async (_url: string | URL | Request, init?: RequestInit) => {
    const assertion = new URLSearchParams(String(init?.body)).get("assertion")!;
    const [h, p, s] = assertion.split(".");
    const b64 = (x: string) => Uint8Array.from(atob(x.replace(/-/g, "+").replace(/_/g, "/")), (c) => c.charCodeAt(0));
    const valid = await crypto.subtle.verify("RSASSA-PKCS1-v1_5", pair.publicKey, b64(s), new TextEncoder().encode(`${h}.${p}`));
    calls.push(`${valid}:${JSON.parse(new TextDecoder().decode(b64(p))).iss}`);
    return Response.json({ access_token: "google-token", expires_in: 3600 });
  }) as typeof fetch;
  try {
    const { accessToken } = await import("./fcm.ts");
    const sa = { client_email: "push@al-marmoom-oasis.iam.gserviceaccount.com", private_key: pem, project_id: "p" };
    assertEquals(await accessToken(sa), "google-token");
    assertEquals(await accessToken(sa), "google-token");
    assertEquals(calls, ["true:push@al-marmoom-oasis.iam.gserviceaccount.com"]);
  } finally {
    globalThis.fetch = realFetch;
  }
});
