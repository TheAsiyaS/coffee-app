import type { Env } from "./env";
import { ApiError } from "./errors";
import { chooseCoffees, parseRequest } from "./match";

const MAX_BODY_LENGTH = 30_000;

export async function handleRequest(request: Request, env: Env): Promise<Response> {
  const origin = request.headers.get("Origin");
  const cors = corsHeaders(origin, env);
  if (!cors) return json({ error: { code: "bad_origin" } }, 403);

  let response: Response;
  try {
    response =
      request.method === "OPTIONS"
        ? new Response(null, { status: 204 })
        : await route(request, env);
  } catch (error) {
    const known =
      error instanceof ApiError
        ? error
        : new ApiError(500, "internal", "Something went wrong.");
    if (known !== error) console.error(error);
    response = json({ error: { code: known.code, message: known.message } }, known.status);
  }

  for (const [name, value] of Object.entries(cors)) response.headers.set(name, value);
  response.headers.set("X-Content-Type-Options", "nosniff");
  return response;
}

async function route(request: Request, env: Env): Promise<Response> {
  switch (`${request.method} ${new URL(request.url).pathname}`) {
    case "GET /health":
      return json({ ok: true });

    case "POST /v1/match": {
      // The app has no online accounts, so the limit is per internet address.
      const ip = request.headers.get("CF-Connecting-IP") ?? "unknown";
      const { success } = await env.MATCH_LIMIT.limit({ key: ip });
      if (!success) {
        throw new ApiError(429, "too_many_requests", "Too many requests. Wait a minute.");
      }
      return json({ picks: await chooseCoffees(parseRequest(await readJson(request)), env) });
    }

    default:
      throw new ApiError(404, "not_found", "Not found.");
  }
}

async function readJson(request: Request): Promise<unknown> {
  const text = await request.text();
  if (text.length > MAX_BODY_LENGTH) {
    throw new ApiError(413, "too_large", "That request is too long.");
  }
  try {
    return JSON.parse(text);
  } catch {
    throw new ApiError(400, "bad_json", "That request cannot be read.");
  }
}

/** Browsers send an Origin. The Android and iOS apps do not. */
function corsHeaders(origin: string | null, env: Env): Record<string, string> | null {
  if (!origin) return {};
  const allowed = env.ALLOWED_ORIGINS.split(",").map((value) => value.trim());
  const isLocal = /^http:\/\/localhost(:\d+)?$/.test(origin);
  if (!isLocal && !allowed.includes(origin)) return null;
  return {
    "Access-Control-Allow-Origin": origin,
    "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
    "Access-Control-Allow-Headers": "Content-Type",
    "Access-Control-Max-Age": "86400",
    Vary: "Origin",
  };
}

function json(body: unknown, status = 200): Response {
  return Response.json(body, { status });
}

export default {
  fetch: (request, env) => handleRequest(request, env),
} satisfies ExportedHandler<Env>;
