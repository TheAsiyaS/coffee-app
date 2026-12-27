import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import type { Env } from "../src/env";
import { handleRequest } from "../src/index";

const env: Env = {
  GEMINI_API_KEY: "gemini-secret",
  GEMINI_MODEL: "test-model",
  ALLOWED_ORIGINS: "https://app.example",
  MATCH_LIMIT: { limit: async () => ({ success: true }) },
};

const wish = {
  wish: "something sweet",
  hour: 20,
  caffeineTodayMg: 126,
  menu: [
    { id: "a", name: "Mocha", about: "Sweet" },
    { id: "b", name: "Latte", about: "Milky" },
  ],
};

const upstream = vi.fn<typeof fetch>();

function call(path: string, init?: RequestInit, settings = env) {
  return handleRequest(new Request(`https://api.example${path}`, init), settings);
}

function match(body: unknown, settings = env) {
  return call("/v1/match", { method: "POST", body: JSON.stringify(body) }, settings);
}

function geminiSays(answer: unknown) {
  const text = typeof answer === "string" ? answer : JSON.stringify(answer);
  upstream.mockResolvedValueOnce(
    Response.json({
      candidates: [{ content: { parts: [{ text: "hidden", thought: true }, { text }] } }],
    }),
  );
}

beforeEach(() => {
  vi.stubGlobal("fetch", upstream);
  vi.spyOn(console, "error").mockImplementation(() => {});
});
afterEach(() => {
  upstream.mockReset();
  vi.unstubAllGlobals();
});

describe("match", () => {
  it("returns the picks and keeps the key in a header", async () => {
    geminiSays({ picks: [{ id: "a", reason: "Sweet and chocolatey." }] });
    const response = await match(wish);
    expect(await response.json()).toEqual({
      picks: [{ id: "a", reason: "Sweet and chocolatey." }],
    });
    const [url, init] = upstream.mock.calls[0]!;
    expect(String(url)).not.toContain("gemini-secret");
    expect(new Headers(init?.headers).get("x-goog-api-key")).toBe("gemini-secret");
  });

  it("only lets Gemini choose ids from the menu", async () => {
    geminiSays({
      picks: [
        { id: "invented", reason: "No." },
        { id: "b", reason: "Yes." },
        { id: "b", reason: "Twice." },
        { id: "a" },
      ],
    });
    expect(await (await match(wish)).json()).toEqual({ picks: [{ id: "b", reason: "Yes." }] });
    const sent = JSON.parse(String(upstream.mock.calls[0]![1]?.body));
    const { schema } = sent.generationConfig.responseFormat.text;
    expect(schema.properties.picks.items.properties.id.enum).toEqual(["a", "b"]);
  });

  it.each([["not JSON"], [{ picks: "none" }], [""]])("has no answer for %j", async (answer) => {
    geminiSays(answer);
    expect((await match(wish)).status).toBe(422);
  });

  it.each([
    ["an empty wish", { ...wish, wish: " " }],
    ["a wish that is too long", { ...wish, wish: "a".repeat(201) }],
    ["a wrong hour", { ...wish, hour: 24 }],
    ["a missing caffeine total", { ...wish, caffeineTodayMg: undefined }],
    ["an empty menu", { ...wish, menu: [] }],
    ["a menu that is too long", { ...wish, menu: Array(61).fill(wish.menu[0]) }],
    ["a broken menu item", { ...wish, menu: [null] }],
    ["no object", null],
  ])("rejects %s without calling Gemini", async (_, body) => {
    expect((await match(body)).status).toBe(400);
    expect(upstream).not.toHaveBeenCalled();
  });

  it("limits requests and their size", async () => {
    const limited = { ...env, MATCH_LIMIT: { limit: async () => ({ success: false }) } };
    expect((await match(wish, limited)).status).toBe(429);
    expect((await match({ ...wish, extra: "a".repeat(30_000) })).status).toBe(413);
  });

  it("hides the details of a Gemini failure", async () => {
    upstream.mockResolvedValueOnce(new Response("bad key gemini-secret", { status: 400 }));
    const response = await match(wish);
    expect(response.status).toBe(502);
    expect(await response.text()).not.toContain("gemini-secret");
  });
});

describe("browser access", () => {
  it("allows listed sites and localhost only", async () => {
    const status = async (origin: string) =>
      (await call("/health", { headers: { Origin: origin } })).status;
    expect(await status("https://app.example")).toBe(200);
    expect(await status("http://localhost:5000")).toBe(200);
    expect(await status("http://localhost.evil.example")).toBe(403);
    expect(await status("https://evil.example")).toBe(403);
  });
});
