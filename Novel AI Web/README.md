# Novel AI Web

Aplikasi Flutter Web untuk obrolan inspiratif dan penulisan novel. Tanpa
konfigurasi layanan online, aplikasi tetap berjalan dengan asisten lokal.
Riwayat dan preferensi disimpan di browser yang digunakan.

## Jalankan lokal

```powershell
flutter pub get
flutter run -d chrome -t main.dart
```

Mode Novel menyediakan konteks tokoh, genre, latar, konflik, bab lanjutan,
dialog, plot twist, status, dan reset cerita. Obrolan Bebas tetap memiliki
jawaban lokal untuk pertanyaan dasar dan hitungan.

## Mengaktifkan jawaban online

Layanan Gemini dengan Google Search memakai Cloudflare Worker sebagai proxy.
API key Gemini disimpan sebagai secret Worker, bukan di kode Flutter atau
GitHub Pages. Panduan deploy dan pengaturan endpoint ada di
[`worker/README.md`](./worker/README.md).

## GitHub Pages

Workflow `.github/workflows/deploy-pages.yml` membangun aplikasi pada setiap
push ke `main` dan menerbitkan hasilnya ke GitHub Pages. Tanpa endpoint online
yang dikonfigurasi, build Pages menggunakan asisten lokal.
