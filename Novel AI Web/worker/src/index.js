const GEMINI_URL = "https://generativelanguage.googleapis.com/v1beta/interactions";
const MODEL = "gemini-3-flash-preview";

export default {
  async fetch(request, env) {
    const origin = request.headers.get("Origin");
    const allowedOrigins = (env.ALLOWED_ORIGINS || "")
      .split(",")
      .map((value) => value.trim())
      .filter(Boolean);
    const originAllowed =
      origin &&
      (allowedOrigins.includes("*") || allowedOrigins.includes(origin));
    const corsHeaders = {
      "Access-Control-Allow-Origin": originAllowed
        ? allowedOrigins.includes("*")
          ? "*"
          : origin
        : "null",
      "Access-Control-Allow-Methods": "POST, OPTIONS",
      "Access-Control-Allow-Headers": "Content-Type",
      "Vary": "Origin",
    };

    if (request.method === "OPTIONS") {
      if (!originAllowed) return json({ error: "Origin tidak diizinkan." }, 403, corsHeaders);
      return new Response(null, { status: 204, headers: corsHeaders });
    }
    if (request.method !== "POST" || new URL(request.url).pathname !== "/chat") {
      return json({ error: "Endpoint tidak ditemukan." }, 404, corsHeaders);
    }
    if (!originAllowed) {
      return json({ error: "Origin website ini tidak diizinkan." }, 403, corsHeaders);
    }
    if (!env.GEMINI_API_KEY) {
      return json({ error: "Secret GEMINI_API_KEY belum dikonfigurasi." }, 500, corsHeaders);
    }

    let body;
    try {
      body = await request.json();
    } catch {
      return json({ error: "Isi permintaan harus berupa JSON yang valid." }, 400, corsHeaders);
    }

    const { mode, messages } = body || {};
    if (
      !["free", "novel"].includes(mode) ||
      !Array.isArray(messages) ||
      messages.length === 0 ||
      messages.length > 12
    ) {
      return json({ error: "Mode atau riwayat percakapan tidak valid." }, 400, corsHeaders);
    }

    const validMessages = messages.every(
      (message) =>
        message &&
        ["user", "model"].includes(message.role) &&
        typeof message.text === "string" &&
        message.text.trim().length > 0 &&
        message.text.length <= 5000,
    );
    if (!validMessages || messages[messages.length - 1].role !== "user") {
      return json({ error: "Pesan percakapan tidak valid." }, 400, corsHeaders);
    }

    const instructions =
      mode === "novel"
        ? "Kamu adalah Novel AI, teman menulis novel berbahasa Indonesia. Bantu pengguna mencari inspirasi dan mengembangkan ide cerita, karakter, alur, konflik, dan adegan. Ikuti konteks percakapan. Jawab kreatif, hangat, dan jangan memaksakan topik teknis."
        : "Kamu adalah Novel AI, teman obrolan berbahasa Indonesia yang membantu mencari inspirasi dan menjawab pertanyaan dengan jelas. Ikuti konteks percakapan, jangan mengarang fakta terbaru, dan gunakan Google Search bila informasi aktual atau sumber web akan membantu. Jangan menawarkan topik coding atau basis data kecuali diminta.";
    const transcript = messages
      .map((message) => `${message.role === "user" ? "Pengguna" : "Novel AI"}: ${message.text}`)
      .join("\n\n");

    let upstream;
    try {
      upstream = await fetch(GEMINI_URL, {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          "x-goog-api-key": env.GEMINI_API_KEY,
        },
        body: JSON.stringify({
          model: MODEL,
          input: `${instructions}\n\nPercakapan:\n${transcript}`,
          tools: [{ type: "google_search" }],
        }),
      });
    } catch {
      return json({ error: "Tidak dapat terhubung ke layanan Gemini." }, 502, corsHeaders);
    }

    const upstreamText = await upstream.text();
    let result;
    try {
      result = JSON.parse(upstreamText);
    } catch {
      return json({ error: "Balasan dari layanan Gemini tidak valid." }, 502, corsHeaders);
    }
    if (!upstream.ok) {
      const message = result.error?.message || `Gemini mengembalikan HTTP ${upstream.status}.`;
      return json({ error: message }, 502, corsHeaders);
    }

    const outputBlocks = (result.steps || [])
      .filter((step) => step.type === "model_output")
      .flatMap((step) => step.content || [])
      .filter((block) => block.type === "text");
    const answer = outputBlocks.map((block) => block.text || "").join("\n").trim();
    if (!answer) {
      return json({ error: "Gemini tidak menghasilkan jawaban teks." }, 502, corsHeaders);
    }

    const sources = [];
    const seenUrls = new Set();
    for (const block of outputBlocks) {
      for (const annotation of block.annotations || []) {
        if (
          annotation.type !== "url_citation" ||
          typeof annotation.url !== "string" ||
          !annotation.url.startsWith("https://") ||
          seenUrls.has(annotation.url)
        ) {
          continue;
        }
        seenUrls.add(annotation.url);
        sources.push({
          title: annotation.title || new URL(annotation.url).hostname,
          url: annotation.url,
        });
      }
    }

    return json({ answer, sources }, 200, corsHeaders);
  },
};

function json(body, status, headers) {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      ...headers,
      "Content-Type": "application/json; charset=utf-8",
    },
  });
}
