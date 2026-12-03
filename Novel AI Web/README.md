# Novel AI Web

Flutter Web chat app. Percakapan dan preferensi disimpan lokal di browser.

## Jalankan lokal

```powershell
flutter pub get
flutter run -d chrome -t main.dart --dart-define=GEMINI_API_KEY=<API_KEY>
```

Jangan commit API key atau memasukkannya ke build web publik. Aplikasi yang
di-host sebagai static site membutuhkan backend/proxy untuk memanggil Gemini
dengan key yang disimpan secara aman di server. Tanpa backend tersebut, UI
dan penyimpanan riwayat tetap tersedia, tetapi jawaban AI tidak dapat diproses.

## GitHub Pages

Workflow `.github/workflows/deploy-pages.yml` membangun aplikasi pada setiap
push ke `main` dan menerbitkan hasilnya ke GitHub Pages.
