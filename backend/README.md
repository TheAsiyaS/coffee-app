# Coffee House API

A small Cloudflare Worker that keeps the Gemini key off the user's device.

`POST /v1/match` takes a wish, the hour, today's caffeine and the menu, and
returns up to three picks with a reason. It allows 8 requests a minute per
internet address.

The app has no online accounts, so anyone who finds the address can call this
route. The rate limit, the size limits and the fixed answer format keep misuse
small. Before you turn on billing for the Gemini key, also set a spending limit
for it in Google Cloud.

## Run and deploy

```sh
npm ci
npm test
cp .dev.vars.example .dev.vars   # add your key, then:
npm run dev

npx wrangler login
npx wrangler secret put GEMINI_API_KEY
npm run deploy
```

If you publish the web app, add its address to `ALLOWED_ORIGINS` in
`wrangler.jsonc`.
