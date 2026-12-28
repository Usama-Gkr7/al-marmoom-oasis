// Runs with Deno (`deno test`) or Node (`node --test --experimental-strip-types`).
import { test } from "node:test";
import { deepStrictEqual as eq } from "node:assert";
import { cleanCode, cleanEmail, decide, MAX_FAILURES, sameCode } from "./review.ts";

const config = { email: "Review@Example.com", code: "246810" };

test("emails are trimmed and lower-cased; junk is refused", () => {
  eq(cleanEmail("  Review@Example.COM "), "review@example.com");
  eq(cleanEmail("no-at-sign"), "");
  eq(cleanEmail(42), "");
});

test("codes must be exactly six digits", () => {
  eq(cleanCode("123456"), "123456");
  eq(cleanCode("12345"), "");
  eq(cleanCode("12345a"), "");
  eq(cleanCode(123456), "");
});

test("codes compare equal only when identical", () => {
  eq(sameCode("246810", "246810"), true);
  eq(sameCode("246810", "246811"), false);
  eq(sameCode("246810", "24681"), false);
});

test("the review sign-in is off until both secrets are set", () => {
  eq(decide({ email: "review@example.com", code: "246810" }, { email: "", code: "" }, 0), "off");
  eq(decide({ email: "review@example.com", code: "246810" }, { email: "review@example.com", code: "12" }, 0), "off");
});

test("only the review email is checked", () => {
  eq(decide({ email: "guest@example.com", code: "246810" }, config, 0), "not_review");
  eq(decide({ email: "review@example.com", code: "246810" }, config, 0), "check");
});

test("five wrong codes lock the account", () => {
  eq(decide({ email: "review@example.com", code: "246810" }, config, MAX_FAILURES - 1), "check");
  eq(decide({ email: "review@example.com", code: "246810" }, config, MAX_FAILURES), "locked");
});
