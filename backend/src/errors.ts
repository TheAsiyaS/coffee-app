/** An error whose message is safe to send to the app. */
export class ApiError extends Error {
  constructor(
    readonly status: number,
    readonly code: string,
    message: string,
  ) {
    super(message);
  }
}

/** Calls another service and turns any failure into an ApiError. */
export async function callUpstream(
  service: string,
  url: URL,
  init?: RequestInit,
): Promise<unknown> {
  let response: Response;
  try {
    response = await fetch(url, { ...init, signal: AbortSignal.timeout(15_000) });
  } catch {
    throw new ApiError(504, "upstream_timeout", `${service} did not answer.`);
  }
  if (response.status === 429) {
    throw new ApiError(429, "upstream_busy", `${service} is busy. Try again soon.`);
  }
  if (!response.ok) {
    // Log the status only. The URL can contain the API key.
    console.error(`${service} answered with status ${response.status}`);
    throw new ApiError(502, "upstream_error", `${service} is not available.`);
  }
  try {
    return await response.json();
  } catch {
    throw new ApiError(502, "upstream_error", `${service} sent a bad answer.`);
  }
}
