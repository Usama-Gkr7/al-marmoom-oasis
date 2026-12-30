import { deepStrictEqual as assertEquals } from "node:assert";
import { buildLiveMessage, buildMessage, coveredByLiveCard, isGoneToken } from "./fcm.ts";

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

Deno.test("a note about one order opens that order on the web", () => {
  const id = "3f2b8c1e-9a4d-4e6f-8b2a-1c3d5e7f9a0b";
  const m = buildMessage("tok", { kind: "ticket", title: "Your turn", body: "", data: { order_id: id } }, "https://a");
  assertEquals(m.message.webpush.fcm_options.link, `https://a/#/order/${id}`);
});

Deno.test("money notifications open the home screen", () => {
  const m = buildMessage(
    "tok",
    { kind: "wallet", title: "AED 200 added", body: "", data: { entry_id: 7 } },
    "https://a",
  );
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
    const valid = await crypto.subtle.verify(
      "RSASSA-PKCS1-v1_5",
      pair.publicKey,
      b64(s),
      new TextEncoder().encode(`${h}.${p}`),
    );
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

Deno.test("a live update is a silent data message that replaces older ones and expires", () => {
  const m = buildLiveMessage("tok", {
    order_id: "u1",
    number: "A105",
    type: "food",
    status: "cooking",
    station: null,
    ahead: 0,
    placed_at_ms: 1798538400000,
    prep_minutes: 15,
    activity: null,
    items: "Karak Chai ×2",
  });
  assertEquals("notification" in m.message, false);
  assertEquals(m.message.android, { priority: "HIGH", ttl: "900s", collapse_key: "live-u1" });
  assertEquals(m.message.data.kind, "live_order");
  assertEquals(m.message.data.ahead, "0");
  assertEquals("station" in m.message.data, false);
});

Deno.test("only food ready and ticket called are covered by the live card", () => {
  const note = (kind: string, status: string) => ({ kind, title: "", body: "", data: { status } });
  assertEquals(coveredByLiveCard(note("order", "ready")), true);
  assertEquals(coveredByLiveCard(note("ticket", "ready")), true);
  assertEquals(coveredByLiveCard(note("order", "cancelled")), false);
  assertEquals(coveredByLiveCard(note("wallet", "ready")), false);
});
