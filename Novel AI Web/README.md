# Novel AI Web

Flutter Web chat app dengan jawaban lokal tanpa API key. Riwayat dan preferensi
disimpan di browser yang digunakan.

## Jalankan lokal

```powershell
flutter pub get
flutter run -d chrome -t main.dart
```

Mode offline dapat menjawab hitungan, sapaan, tanggal, dan topik dasar seperti
Flutter, basis data, AI, fotosintesis, perubahan iklim, internet, gravitasi,
serta keamanan akun. Di mode Novel, aplikasi dapat membuat cerita pendek
bertahap; balas `lanjut` untuk bab selanjutnya. Konteks cerita disimpan pada
obrolan aktif dan dipulihkan saat riwayat dibuka.

Kemampuannya terbatas dan tidak setara model generatif seperti Gemini. Jawaban
dibuat dari pengetahuan dan pola bawaan aplikasi, bukan hasil pencarian web atau
pemahaman model besar. Untuk pertanyaan di luar pengetahuan bawaan, aplikasi
akan memberi tahu bahwa ia belum tahu alih-alih mengarang jawaban.

## GitHub Pages

Workflow `.github/workflows/deploy-pages.yml` membangun aplikasi pada setiap
push ke `main` dan menerbitkan hasilnya ke GitHub Pages.
