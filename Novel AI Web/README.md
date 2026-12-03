# Novel AI Web

Flutter Web chat app dengan jawaban lokal tanpa API key. Riwayat dan preferensi
disimpan di browser yang digunakan.

## Jalankan lokal

```powershell
flutter pub get
flutter run -d chrome -t main.dart
```

Mode offline dapat menjawab hitungan, sapaan umum (termasuk variasi seperti
`haloo`), dan pengetahuan dasar seperti Flutter, basis data, AI, fotosintesis,
perubahan iklim, hujan, warna langit, Bumi, oksigen, komputer, demokrasi,
keamanan akun, serta beberapa fakta umum. Tanyakan `apa yang kamu ketahui`
untuk melihat gambaran kemampuannya. Di mode Novel, pertanyaan umum tetap
dijawab; aplikasi juga dapat membuat cerita pendek bertahap. Balas `lanjut`
untuk bab berikutnya. Konteks cerita disimpan pada obrolan aktif dan dipulihkan
saat riwayat dibuka.

Kemampuannya terbatas dan tidak setara model generatif seperti Gemini. Jawaban
dibuat dari pengetahuan dan pola bawaan aplikasi, bukan hasil pencarian web atau
pemahaman model besar. Jika maksud pertanyaan belum dipahami, aplikasi akan
meminta pengguna menjelaskannya kembali dengan sopan alih-alih memberi jawaban
yang tidak nyambung.

## GitHub Pages

Workflow `.github/workflows/deploy-pages.yml` membangun aplikasi pada setiap
push ke `main` dan menerbitkan hasilnya ke GitHub Pages.
