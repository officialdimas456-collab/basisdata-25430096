// =========================================================
// NOVEL AI - Mesin Chatbot Lokal Client-Side + Web Speech API
// 100% Tanpa API Key & Tanpa Server Eksternal
// =========================================================

const form = document.getElementById("chat-form");
const input = document.getElementById("prompt-input");
const sendBtn = document.getElementById("send-btn");
const micBtn = document.getElementById("mic-btn");
const voiceHint = document.getElementById("voice-hint");
const ttsToggleBtn = document.getElementById("tts-toggle");

const messagesEl = document.getElementById("messages");
const emptyStateEl = document.getElementById("empty-state");

const drawer = document.getElementById("drawer");
const backdrop = document.getElementById("backdrop");
const openDrawerBtn = document.getElementById("open-drawer");
const closeDrawerBtn = document.getElementById("close-drawer");
const drawerNewChatBtn = document.getElementById("drawer-new-chat");
const topNewChatBtn = document.getElementById("top-new-chat");
const drawerPrompts = document.querySelectorAll(".drawer-item[data-prompt]");
const modeFreeBtn = document.getElementById("mode-free");
const modeNovelBtn = document.getElementById("mode-novel");

// Jalankan hanya jika halaman HTML menyediakan seluruh elemen obrolan.
// Flutter Web menggunakan UI Dart dan tidak membutuhkan script DOM ini.
if (
  form &&
  input &&
  sendBtn &&
  micBtn &&
  voiceHint &&
  ttsToggleBtn &&
  messagesEl &&
  emptyStateEl &&
  drawer &&
  backdrop &&
  openDrawerBtn &&
  closeDrawerBtn &&
  drawerNewChatBtn &&
  topNewChatBtn &&
  modeFreeBtn &&
  modeNovelBtn
) {
// Memori lokal browser
const STORAGE_KEY = "novel_ai_local_state_v1";
let state = loadState();
let voiceReplyEnabled = false;

function loadState() {
  try {
    const saved = JSON.parse(localStorage.getItem(STORAGE_KEY));
    if (saved && Array.isArray(saved.messages)) return saved;
  } catch (_) {}
  return {
    mode: "free",
    userName: "",
    lastTopic: "",
    messages: []
  };
}

function saveState() {
  try {
    localStorage.setItem(STORAGE_KEY, JSON.stringify(state));
  } catch (_) {}
}

// =========================================================
// 1. WEB SPEECH API: Text-to-Speech (AI Berbicara)
// =========================================================
function speakText(text) {
  if (!voiceReplyEnabled || !("speechSynthesis" in window)) return;
  window.speechSynthesis.cancel();
  const utter = new SpeechSynthesisUtterance(text);
  utter.lang = "id-ID";
  utter.rate = 1.03;
  utter.pitch = 1.0;
  window.speechSynthesis.speak(utter);
}

ttsToggleBtn.addEventListener("click", () => {
  voiceReplyEnabled = !voiceReplyEnabled;
  ttsToggleBtn.classList.toggle("voice-on", voiceReplyEnabled);
  if (!voiceReplyEnabled && "speechSynthesis" in window) {
    window.speechSynthesis.cancel();
  } else if (voiceReplyEnabled) {
    speakText("Suara balasan Novel AI aktif.");
  }
});

// =========================================================
// 2. WEB SPEECH API: Speech-to-Text (Filter Suara Mikrofon)
// =========================================================
const SpeechRecognition =
  window.SpeechRecognition || window.webkitSpeechRecognition;
let recognition = null;
let isRecording = false;

if (SpeechRecognition) {
  recognition = new SpeechRecognition();
  recognition.lang = "id-ID";
  recognition.interimResults = true;
  recognition.continuous = false;

  recognition.onstart = () => {
    isRecording = true;
    micBtn.classList.add("recording");
    voiceHint.textContent = "Mendengarkan suara kamu...";
    voiceHint.classList.add("show");
  };

  recognition.onresult = (event) => {
    let transcript = "";
    for (let i = event.resultIndex; i < event.results.length; i++) {
      transcript += event.results[i][0].transcript;
    }
    input.value = transcript.trim();
  };

  recognition.onerror = (event) => {
    voiceHint.textContent = `Mikrofon: ${event.error}`;
    setTimeout(() => voiceHint.classList.remove("show"), 2000);
  };

  recognition.onend = () => {
    isRecording = false;
    micBtn.classList.remove("recording");
    voiceHint.classList.remove("show");
    if (input.value.trim()) {
      form.requestSubmit();
    }
  };
}

micBtn.addEventListener("click", () => {
  if (!recognition) {
    alert("Browser ini belum mendukung Web Speech API (coba gunakan Chrome/Edge).");
    return;
  }
  if (isRecording) {
    recognition.stop();
  } else {
    recognition.start();
  }
});

// =========================================================
// 3. MESIN RESPONS AI LOKAL (Kontekstual & Interaktif)
// =========================================================
function pick(arr) {
  return arr[Math.floor(Math.random() * arr.length)];
}

function tryCalculate(text) {
  const cleaned = text
    .toLowerCase()
    .replace(/berapa|hasil|hitung|dari|=|\?/g, "")
    .replace(/x/g, "*")
    .replace(/:/g, "/")
    .trim();

  if (/^[0-9+\-*/().\s]+$/.test(cleaned) && /[0-9]/.test(cleaned) && /[+\-*/]/.test(cleaned)) {
    try {
      const result = Function(`"use strict"; return (${cleaned})`)();
      if (typeof result === "number" && Number.isFinite(result)) {
        return `Hasil perhitungan dari **${cleaned}** adalah **${result}**.`;
      }
    } catch (_) {}
  }
  return null;
}

function generateLocalNovelReply(rawText) {
  const text = rawText.trim();
  const lower = text.toLowerCase();
  const callName = state.userName ? `, ${state.userName}` : "";

  // Deteksi perkenalan nama
  const nameMatch = text.match(/(?:nama saya|namaku|panggil saya|aku)\s+([a-zA-Z]+)/i);
  if (nameMatch && !["adalah", "mau", "ingin", "lagi", "sedang", "suka"].includes(nameMatch[1].toLowerCase())) {
    state.userName = nameMatch[1][0].toUpperCase() + nameMatch[1].slice(1);
    return `Salam kenal, ${state.userName}! Aku sudah mengingat namamu. Sekarang mau ngobrol santai, bahas ide proyek, atau merancang cerita novel?`;
  }

  // Kalkulator cepat
  const calc = tryCalculate(text);
  if (calc) return calc;

  // Sapaan
  if (/^(halo|hai|hi|pagi|siang|sore|malam|assalamualaikum|p|tes)\b/.test(lower)) {
    return pick([
      `Halo${callName}! Ada topik seru atau pertanyaan apa yang lagi ada di pikiranmu sekarang?`,
      `Hai${callName}! Aku siap menemani kamu ngobrol. Mau tanya hal teknis, curhat santai, atau bikin cerita?`,
      `Halo${callName}! Senang bisa ngobrol lagi. Cerita dong, lagi sibuk ngerjain apa hari ini?`
    ]);
  }

  // Tanya identitas AI
  if (/siapa kamu|kamu siapa|kamu ai apa|tentang kamu/.test(lower)) {
    return `Aku **Novel AI**, asisten obrolan dan studio cerita yang berjalan langsung di browser kamu tanpa perlu API key. Aku bisa mengingat konteks obrolan kita, membantu menghitung cepat, menemani diskusi bebas, dan merancang ide novel.`;
  }

  // Waktu & Tanggal
  if (/jam berapa|tanggal berapa|hari apa|waktu sekarang/.test(lower)) {
    const now = new Date();
    const waktu = now.toLocaleString("id-ID", {
      weekday: "long",
      day: "numeric",
      month: "long",
      year: "numeric",
      hour: "2-digit",
      minute: "2-digit"
    });
    return `Sekarang menunjukkan **${waktu}**. Ada jadwal atau target yang mau kamu selesaikan hari ini${callName}?`;
  }

  // Perasaan / curhat
  if (/capek|lelah|pusing|stres|galau|sedih|bosan|gabut/.test(lower)) {
    state.lastTopic = "istirahat & semangat";
    return pick([
      `Wajar banget merasa begitu${callName}. Coba tarik napas sebentar, minum air putih, dan istirahatkan mata dari layar 5–10 menit. Mau cerita apa yang bikin capek, atau mau aku kasih ide hiburan ringan?`,
      `Pelan-pelan saja${callName}, tidak semua hal harus selesai detik ini juga. Kalau lagi gabut atau jenuh, kita bisa brainstorming ide cerita seru atau tebak-tebakan ringan.`
    ]);
  }

  // Motivasi
  if (/motivasi|semangat|quotes|kutipan/.test(lower)) {
    return pick([
      `"Progres kecil yang konsisten setiap hari jauh lebih kuat daripada rencana besar yang hanya disimpan di kepala." Semangat terus ya${callName}!`,
      `"Setiap bab besar selalu dimulai dari satu kalimat pertama yang berani ditulis." Kamu pasti bisa menyelesaikannya${callName}!`
    ]);
  }

  // Mode Novel & Cerita (atau kata kunci cerita/novel/karakter/premis)
  if (state.mode === "novel" || /novel|cerita|premis|tokoh|karakter|sinopsis|bab|fantasi|konflik|alur/.test(lower)) {
    state.lastTopic = "penulisan novel";
    if (/karakter|tokoh/.test(lower)) {
      return `Berikut konsep karakter yang bisa kamu pakai${callName}:\n\n• **Nama:** Arka Pratama\n• **Sifat Utama:** Tenang, pengamat tajam, namun sulit percaya pada orang baru\n• **Rahasia:** Menyimpan peta kuno yang hanya muncul saat hujan turun\n• **Konflik Batin:** Harus memilih antara menyelamatkan kota atau melindungi janji keluarganya.\n\nMau kita ubah latar waktunya atau tambah karakter pendampingnya?`;
    }
    if (/konflik|twist/.test(lower)) {
      return `Ide *plot twist* untuk ceritamu${callName}:\n\n1. **Mentor adalah Dalang:** Orang yang selama ini melatih tokoh utama ternyata menyiapkan tokoh utama sebagai kunci pembuka segel terakhir.\n2. **Ingatan Palsu:** Kota yang mereka lindungi sebenarnya adalah ilusi yang menjaga agar monster di luar tidak sadar bahwa segel sudah retak.\n\nTwist nomor berapa yang paling cocok dengan gaya ceritamu?`;
    }
    return `Berikut premis cerita yang bisa langsung kamu kembangkan${callName}:\n\n**Judul Sementara:** *Bayangan di Balik Perpustakaan Ungu*\n**Premis:** Di sebuah kota yang melarang warga menyimpan kenangan masa lalu, seorang penjaga arsip muda menemukan sebuah buku kosong yang otomatis menuliskan masa depan setiap kali ia mengajukan pertanyaan.\n\nMau lanjut kita buatkan **garis besar Bab 1**, **profil tokoh antagonis**, atau **dialog pembukanya**?`;
  }

  // Coding / Pemrograman
  if (/coding|koding|html|css|javascript|js|flutter|dart|error|bug|aplikasi|website/.test(lower)) {
    state.lastTopic = "pemrograman";
    return `Mantap${callName}! Dalam pengembangan aplikasi atau website, langkah paling efektif adalah memastikan struktur tampilan (UI), alur data/state, dan penanganan *error* berjalan terpisah dan rapi.\n\nBagian kode atau fitur spesifik mana yang sedang kamu kerjakan sekarang? Ceritakan detailnya supaya bisa kita bedah bareng.`;
  }

  // Respons kontekstual lanjutan berdasarkan topik sebelumnya
  if (/lanjut|terus|detail|contohnya|gimana caranya|kenapa/.test(lower) && state.lastTopic) {
    return `Melanjutkan pembahasan kita soal **${state.lastTopic}**${callName}: kuncinya ada pada memecah masalah menjadi bagian-bagian kecil yang bisa langsung diuji satu per satu. Bagian mana yang ingin kamu dalami lebih dulu?`;
  }

  // Jawaban umum adaptif untuk pertanyaan bebas apa pun
  state.lastTopic = text.slice(0, 40);
  return pick([
    `Pertanyaan menarik${callName}! Mengenai **"${text}"**, inti utamanya adalah melihat tujuan akhirnya terlebih dahulu lalu menyusun langkah paling praktis untuk mencapainya. Menurutmu sendiri, bagian mana dari hal ini yang paling penting buat kamu sekarang?`,
    `Aku menangkap maksudmu soal **"${text}"**${callName}. Supaya pembahasan kita makin pas dengan yang kamu butuhkan, kamu lebih tertarik melihatnya dari sisi **langkah praktis**, **ide kreatif**, atau **analisis singkatnya**?`,
    `Siap${callName}! Kalau membahas **"${text}"**, ada beberapa sudut pandang yang bisa kita ambil tergantung target yang ingin kamu capai. Ceritakan sedikit konteksnya agar jawabanku makin tepat sasaran.`
  ]);
}

// =========================================================
// 4. KONTROL UI & RENDER CHAT
// =========================================================
function toggleDrawer(open) {
  drawer.classList.toggle("open", open);
  backdrop.classList.toggle("open", open);
}

openDrawerBtn.addEventListener("click", () => toggleDrawer(true));
closeDrawerBtn.addEventListener("click", () => toggleDrawer(false));
backdrop.addEventListener("click", () => toggleDrawer(false));

function updateEmptyState() {
  const titleEl = emptyStateEl?.querySelector(".empty-title");
  const subEl = emptyStateEl?.querySelector(".empty-sub");
  if (!titleEl || !subEl) return;

  if (state.mode === "free") {
    titleEl.textContent = state.userName ? `Halo, ${state.userName}.` : "Obrolan Bebas.";
    subEl.textContent = "Ketik atau tekan mikrofon untuk ngobrol langsung—100% tanpa API key.";
    input.placeholder = "Tanya atau ajak ngobrol...";
  } else {
    titleEl.textContent = state.userName ? `Studio Novel, ${state.userName}.` : "Halo, Penulis.";
    subEl.textContent = "Rancang premis, karakter, konflik, dan dialog cerita novelmu.";
    input.placeholder = "Tulis ide cerita...";
  }
}

function appendBubble(role, text) {
  if (emptyStateEl) emptyStateEl.style.display = "none";
  const bubble = document.createElement("div");
  bubble.className = `bubble ${role === "user" ? "user" : "assistant"}`;
  bubble.textContent = text.replace(/\*\*/g, "");
  messagesEl.appendChild(bubble);
  messagesEl.scrollTop = messagesEl.scrollHeight;
}

function renderSavedMessages() {
  modeFreeBtn.classList.toggle("active", state.mode === "free");
  modeNovelBtn.classList.toggle("active", state.mode === "novel");
  updateEmptyState();

  if (state.messages.length === 0) {
    emptyStateEl.style.display = "block";
    return;
  }
  emptyStateEl.style.display = "none";
  state.messages.forEach((m) => appendBubble(m.role, m.text));
}

function setMode(newMode) {
  state.mode = newMode;
  state.messages = [];
  saveState();
  messagesEl.innerHTML = "";
  messagesEl.appendChild(emptyStateEl);
  emptyStateEl.style.display = "block";
  modeFreeBtn.classList.toggle("active", newMode === "free");
  modeNovelBtn.classList.toggle("active", newMode === "novel");
  updateEmptyState();
  toggleDrawer(false);
}

modeFreeBtn.addEventListener("click", () => setMode("free"));
modeNovelBtn.addEventListener("click", () => setMode("novel"));

function resetChat() {
  state.messages = [];
  saveState();
  messagesEl.innerHTML = "";
  messagesEl.appendChild(emptyStateEl);
  emptyStateEl.style.display = "block";
  updateEmptyState();
  toggleDrawer(false);
}

drawerNewChatBtn.addEventListener("click", resetChat);
topNewChatBtn.addEventListener("click", resetChat);

drawerPrompts.forEach((btn) => {
  btn.addEventListener("click", () => {
    input.value = btn.dataset.prompt || "";
    toggleDrawer(false);
    form.requestSubmit();
  });
});

form.addEventListener("submit", (e) => {
  e.preventDefault();
  const text = input.value.trim();
  if (!text) return;

  appendBubble("user", text);
  state.messages.push({ role: "user", text });
  saveState();
  input.value = "";

  const typingEl = document.createElement("div");
  typingEl.className = "typing";
  typingEl.textContent = "Novel AI sedang mengetik...";
  messagesEl.appendChild(typingEl);
  messagesEl.scrollTop = messagesEl.scrollHeight;

  setTimeout(() => {
    typingEl.remove();
    const reply = generateLocalNovelReply(text);
    appendBubble("assistant", reply);
    state.messages.push({ role: "assistant", text: reply });
    saveState();
    speakText(reply.replace(/\*\*/g, ""));
  }, 420);
});

// Muat riwayat tersimpan saat halaman dibuka
renderSavedMessages();
}