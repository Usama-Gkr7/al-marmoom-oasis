// The one response shape every Edge Function uses (docs/development-standards.md, section 10).

export function ok(data: unknown, status = 200): Response {
  return Response.json({ data }, { status });
}

export function fail(
  status: number,
  code: string,
  message: string,
  details?: Record<string, unknown>,
): Response {
  return Response.json({ error: { code, message, details } }, { status });
}
