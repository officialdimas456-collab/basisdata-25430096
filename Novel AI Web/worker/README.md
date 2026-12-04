# Online Gemini service

The Cloudflare Worker keeps the Gemini API key out of the Flutter website and
uses Google Search grounding for online answers.

1. Create a Gemini API key at https://aistudio.google.com/apikey.
2. Set `ALLOWED_ORIGINS` in `wrangler.toml` to the exact origin of your website.
3. From this folder, run `npx wrangler secret put GEMINI_API_KEY`, then
   `npx wrangler deploy`.
4. Run/build Flutter with
   `--dart-define=NOVEL_AI_API_URL=https://YOUR-WORKER.workers.dev/chat`.

For local web development, add the exact local origin (for example
`http://localhost:5000`) to the comma-separated `ALLOWED_ORIGINS` value.
Before sharing the site publicly, configure Cloudflare rate limiting for
`POST /chat`; origin checks alone do not prevent direct API requests.
